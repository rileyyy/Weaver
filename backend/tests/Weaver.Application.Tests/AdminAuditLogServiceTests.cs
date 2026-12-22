using Weaver.Application.Services;
using Weaver.Domain;
using Weaver.Domain.Exceptions;
using Weaver.Infrastructure;

namespace Weaver.Application.Tests;

[TestFixture]
public class AdminAuditLogServiceTests
{
    private WeaverDbContext _db = null!;
    private FakeCallerContext _caller = null!;
    private AdminAuditLogService _auditLog = null!;
    private User _admin = null!;
    private User _otherAdmin = null!;

    [SetUp]
    public void SetUp()
    {
        _db = TestDatabase.Create(new FixedTimeProvider(new DateTimeOffset(2026, 12, 22, 12, 0, 0, TimeSpan.Zero)));
        _admin = TestUsers.Add(_db, "admin", isAdmin: true);
        _otherAdmin = TestUsers.Add(_db, "other", isAdmin: true);
        _caller = new FakeCallerContext(_admin.Id);
        _auditLog = new AdminAuditLogService(_db, new AdminAuthorizer(_db), _caller);
    }

    [TearDown]
    public void TearDown() => _db.Dispose();

    [Test]
    public async Task ListAsync_IsNewestFirst_AndPagesByOffset()
    {
        Add(_admin, AdminAuditAction.SpaceCreated, "first");
        Add(_admin, AdminAuditAction.SpaceCreated, "second");
        Add(_admin, AdminAuditAction.SpaceCreated, "third");

        var first = await _auditLog.ListAsync(null, null, offset: 0, limit: 2);
        var last = await _auditLog.ListAsync(null, null, offset: 2, limit: 2);

        Assert.Multiple(() =>
        {
            Assert.That(first.Entries.Select(e => e.TargetName), Is.EqualTo(new[] { "third", "second" }));
            Assert.That(first.NextOffset, Is.EqualTo(2));
            Assert.That(last.Entries.Select(e => e.TargetName), Is.EqualTo(new[] { "first" }));
            Assert.That(last.NextOffset, Is.Null);
        });
    }

    [Test]
    public async Task ListAsync_FiltersByActorAndByAction()
    {
        Add(_admin, AdminAuditAction.SpaceCreated, "mine");
        Add(_otherAdmin, AdminAuditAction.SpaceCreated, "theirs");
        Add(_otherAdmin, AdminAuditAction.UserCreated, "their user");

        var byActor = await _auditLog.ListAsync(_otherAdmin.Id, null, 0, 50);
        var byAction = await _auditLog.ListAsync(null, $" {AdminAuditAction.SpaceCreated} ", 0, 50);
        var byBoth = await _auditLog.ListAsync(_otherAdmin.Id, AdminAuditAction.SpaceCreated, 0, 50);

        Assert.Multiple(() =>
        {
            Assert.That(byActor.Entries.Select(e => e.TargetName), Is.EqualTo(new[] { "their user", "theirs" }));
            Assert.That(byAction.Entries.Select(e => e.TargetName), Is.EqualTo(new[] { "theirs", "mine" }));
            Assert.That(byBoth.Entries.Select(e => e.TargetName), Is.EqualTo(new[] { "theirs" }));
        });
    }

    [Test]
    public void ListAsync_ByANonAdmin_IsForbidden()
    {
        var member = TestUsers.Add(_db, "member");
        _caller.Current = new Auth.Caller(member.Id, null, null);

        Assert.ThrowsAsync<AdminRequiredException>(() => _auditLog.ListAsync(null, null, 0, 50));
    }

    [Test]
    public void ListAsync_WithABadPage_IsAValidationError()
    {
        Assert.Multiple(() =>
        {
            Assert.ThrowsAsync<DomainValidationException>(() => _auditLog.ListAsync(null, null, -1, 50));
            Assert.ThrowsAsync<DomainValidationException>(
                () => _auditLog.ListAsync(null, null, 0, AdminAuditLogService.MaxPageSize + 1));
        });
    }

    private void Add(User actor, string action, string targetName)
    {
        _db.AdminAuditLog.Add(AdminAuditEntry.Record(
            actor.Id, actor.Username, action, AdminAuditTargetType.Space, Guid.NewGuid(), targetName, null));
        _db.SaveChanges();
    }
}
