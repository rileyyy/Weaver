using Microsoft.EntityFrameworkCore;
using Weaver.Application.Auth;
using Weaver.Application.Services;
using Weaver.Domain;
using Weaver.Domain.Exceptions;
using Weaver.Infrastructure;

namespace Weaver.Application.Tests;

/// <summary>
/// Every admin write records one audit log entry (ADR-0011), saved with the change: a refused or
/// failed one records nothing, and no secret ever reaches an entry. Run undo is covered in
/// <see cref="RunUndoServiceTests"/>.
/// </summary>
[TestFixture]
public class AdminAuditRecordingTests
{
    private const string ValidPassword = "correct horse battery";

    private FixedTimeProvider _clock = null!;
    private SwitchableSaveFailure _saveFailure = null!;
    private WeaverDbContext _db = null!;
    private FakeCallerContext _caller = null!;
    private UserAdministrationService _users = null!;
    private AgentAccountService _agents = null!;
    private ServerSettingsService _settings = null!;
    private SpaceService _spaces = null!;
    private StatusService _statuses = null!;
    private WorkItemTypeService _types = null!;
    private WorkItemPriorityService _priorities = null!;
    private CustomFieldService _fields = null!;
    private User _admin = null!;
    private User _member = null!;
    private TestSpace _home = null!;

    [SetUp]
    public void SetUp()
    {
        _clock = new FixedTimeProvider(new DateTimeOffset(2026, 12, 22, 12, 0, 0, TimeSpan.Zero));
        _saveFailure = new SwitchableSaveFailure();
        _db = TestDatabase.Create(_clock, _saveFailure);
        _admin = TestUsers.Add(_db, "admin", isAdmin: true);
        _member = TestUsers.Add(_db, "member");
        _home = TestSpaces.Add(_db, "Home");
        _caller = new FakeCallerContext(_admin.Id);
        var admins = new AdminAuthorizer(_db);
        _users = new UserAdministrationService(_db, admins, new CountingPasswordHasher(), _clock, _caller);
        _agents = new AgentAccountService(_db, admins, _caller, _users, _clock);
        _settings = new ServerSettingsService(_db, admins);
        _spaces = new SpaceService(_db, admins, _caller);
        _statuses = new StatusService(_db, admins, new FixedServerCalendar(), _caller);
        _types = new WorkItemTypeService(_db, admins, _caller);
        _priorities = new WorkItemPriorityService(_db, admins, _caller);
        _fields = new CustomFieldService(_db, admins, _caller);
    }

    [TearDown]
    public void TearDown() => _db.Dispose();

    [Test]
    public async Task CreatingAUser_RecordsTheAdminTheTargetAndItsSettings_ButNotThePassword()
    {
        var created = await _users.CreateAsync(_admin.Id, "Bob", ValidPassword, isAdmin: true);

        var entry = await SingleEntryAsync();
        Assert.Multiple(() =>
        {
            Assert.That(entry.Action, Is.EqualTo(AdminAuditAction.UserCreated));
            Assert.That(entry.ActorUserId, Is.EqualTo(_admin.Id));
            Assert.That(entry.ActorUsername, Is.EqualTo("admin"));
            Assert.That(entry.TargetType, Is.EqualTo(AdminAuditTargetType.User));
            Assert.That(entry.TargetId, Is.EqualTo(created.Id));
            Assert.That(entry.TargetName, Is.EqualTo("Bob"));
            Assert.That(entry.CreatedAtUtc, Is.EqualTo(_clock.GetUtcNow()));
            Assert.That(entry.Details, Is.EqualTo("""{"username":"Bob","isAdmin":true}"""));
        });
        AssertNoSecrets(entry, ValidPassword, created.PasswordHash!);
    }

    [Test]
    public async Task ResettingAPassword_RecordsOnlyThatItHappened()
    {
        await _users.ResetPasswordAsync(_admin.Id, _member.Id, ValidPassword);

        var entry = await SingleEntryAsync();
        var member = await _db.Users.AsNoTracking().SingleAsync(u => u.Id == _member.Id);
        Assert.Multiple(() =>
        {
            Assert.That(entry.Action, Is.EqualTo(AdminAuditAction.UserPasswordReset));
            Assert.That(entry.TargetId, Is.EqualTo(_member.Id));
            Assert.That(entry.Details, Is.Null);
        });
        AssertNoSecrets(entry, ValidPassword, member.PasswordHash!);
    }

    [Test]
    public async Task RenamingAUser_RecordsTheOldAndNewName_AndTheAdminsNameAsItWas()
    {
        await _users.RenameAsync(_admin.Id, _admin.Id, "chief");

        var entry = await SingleEntryAsync();
        Assert.Multiple(() =>
        {
            Assert.That(entry.Action, Is.EqualTo(AdminAuditAction.UserRenamed));
            Assert.That(entry.ActorUsername, Is.EqualTo("admin"));
            Assert.That(entry.TargetName, Is.EqualTo("chief"));
            Assert.That(entry.Details, Is.EqualTo("""{"before":"admin","after":"chief"}"""));
        });
    }

    [Test]
    public async Task GrantingAndRevokingAdmin_EachRecordTheirOwnAction_AndGrantingAgainRecordsNothing()
    {
        await _users.SetAdminAsync(_admin.Id, _member.Id, true);
        await _users.SetAdminAsync(_admin.Id, _member.Id, true);
        await _users.SetAdminAsync(_admin.Id, _member.Id, false);

        Assert.That(await ActionsAsync(), Is.EqualTo(new[]
        {
            AdminAuditAction.UserAdminGranted,
            AdminAuditAction.UserAdminRevoked,
        }));
    }

    [Test]
    public async Task DeletingAUser_KeepsItsNameInTheEntry()
    {
        await _users.DeleteAsync(_admin.Id, _member.Id);

        var entry = await SingleEntryAsync();
        Assert.Multiple(() =>
        {
            Assert.That(entry.Action, Is.EqualTo(AdminAuditAction.UserDeleted));
            Assert.That(entry.TargetId, Is.EqualTo(_member.Id));
            Assert.That(entry.TargetName, Is.EqualTo("member"));
        });
    }

    [Test]
    public async Task ARefusedChange_RecordsNothing()
    {
        Assert.Multiple(() =>
        {
            Assert.ThrowsAsync<AdminRequiredException>(() => _users.CreateAsync(_member.Id, "eve", ValidPassword, true));
            Assert.ThrowsAsync<OwnAccountChangeException>(() => _users.DeleteAsync(_admin.Id, _admin.Id));
            Assert.ThrowsAsync<LastAdminException>(() => _users.SetAdminAsync(_admin.Id, _admin.Id, false));
            Assert.ThrowsAsync<UsernameTakenException>(() => _users.RenameAsync(_admin.Id, _member.Id, "ADMIN"));
        });

        Assert.That(await _db.AdminAuditLog.AnyAsync(), Is.False);
    }

    [Test]
    public async Task AChangeWhoseSaveFails_RecordsNothing()
    {
        _saveFailure.Fail = true;
        Assert.ThrowsAsync<InvalidOperationException>(() => _users.UnlockAsync(_admin.Id, _member.Id));
        _saveFailure.Fail = false;

        Assert.That(await _db.AdminAuditLog.AsNoTracking().AnyAsync(), Is.False);
    }

    [Test]
    public async Task CreatingAnAgent_RecordsItsNameDescriptionAndHandle()
    {
        var agent = await _agents.CreateAsync("Researcher", "Looks things up", "researcher");

        var entry = await SingleEntryAsync();
        Assert.Multiple(() =>
        {
            Assert.That(entry.Action, Is.EqualTo(AdminAuditAction.AgentCreated));
            Assert.That(entry.TargetType, Is.EqualTo(AdminAuditTargetType.Agent));
            Assert.That(entry.TargetId, Is.EqualTo(agent.Id));
            Assert.That(
                entry.Details,
                Is.EqualTo("""{"name":"Researcher","description":"Looks things up","handle":"researcher"}"""));
        });
    }

    [Test]
    public async Task IssuingAKey_RecordsWhichKey_ButNeverTheKeyOrItsHash()
    {
        var agent = await _agents.CreateAsync("Researcher", null, null);

        var issued = await _agents.IssueKeyAsync(agent.Id, "laptop", ApiKeyScope.ReadOnly);

        var entry = await _db.AdminAuditLog.AsNoTracking().OrderBy(e => e.Id).LastAsync();
        Assert.Multiple(() =>
        {
            Assert.That(entry.Action, Is.EqualTo(AdminAuditAction.AgentKeyIssued));
            Assert.That(entry.TargetId, Is.EqualTo(agent.Id));
            Assert.That(
                entry.Details,
                Is.EqualTo($$"""{"keyId":"{{issued.ApiKey.Id}}","label":"laptop","scope":"ReadOnly"}"""));
        });
        AssertNoSecrets(entry, issued.Key, issued.ApiKey.KeyHash);
    }

    [Test]
    public async Task RevokingAKey_IsRecordedOnce()
    {
        var agent = await _agents.CreateAsync("Researcher", null, null);
        var issued = await _agents.IssueKeyAsync(agent.Id, "laptop", ApiKeyScope.ReadWrite);

        await _agents.RevokeKeyAsync(agent.Id, issued.ApiKey.Id);
        await _agents.RevokeKeyAsync(agent.Id, issued.ApiKey.Id);

        Assert.That(
            (await ActionsAsync()).Count(a => a == AdminAuditAction.AgentKeyRevoked),
            Is.EqualTo(1));
    }

    [Test]
    public async Task DeactivatingAnAgent_IsRecordedOnceAsAnAgentAction()
    {
        var agent = await _agents.CreateAsync("Researcher", null, null);

        await _agents.SetActiveAsync(agent.Id, false);

        var entry = await _db.AdminAuditLog.AsNoTracking().OrderBy(e => e.Id).LastAsync();
        Assert.Multiple(async () =>
        {
            Assert.That(entry.Action, Is.EqualTo(AdminAuditAction.AgentDeactivated));
            Assert.That(entry.TargetType, Is.EqualTo(AdminAuditTargetType.Agent));
            Assert.That(await _db.AdminAuditLog.CountAsync(), Is.EqualTo(2));
        });
    }

    [Test]
    public async Task ChangingTheTimeZone_RecordsBeforeAndAfter_AndSettingItAgainRecordsNothing()
    {
        await _settings.SetTimeZoneAsync(_admin.Id, "Europe/London");
        await _settings.SetTimeZoneAsync(_admin.Id, "Europe/London");

        var entry = await SingleEntryAsync();
        Assert.Multiple(() =>
        {
            Assert.That(entry.Action, Is.EqualTo(AdminAuditAction.ServerTimeZoneChanged));
            Assert.That(entry.TargetType, Is.EqualTo(AdminAuditTargetType.ServerSettings));
            Assert.That(entry.TargetId, Is.Null);
            Assert.That(entry.Details, Is.EqualTo("""{"before":"UTC","after":"Europe/London"}"""));
        });
    }

    [Test]
    public async Task AnInvalidSetting_RecordsNothing()
    {
        Assert.ThrowsAsync<DomainValidationException>(() => _settings.SetTrashRetentionAsync(_admin.Id, -1));

        Assert.That(await _db.AdminAuditLog.AnyAsync(), Is.False);
    }

    [Test]
    public async Task CreatingAndRenamingASpace_AreRecorded()
    {
        var space = await _spaces.CreateAsync("Garden");
        await _spaces.RenameAsync(space.Id, "Allotment");
        await _spaces.RenameAsync(space.Id, "Allotment");

        var entries = await _db.AdminAuditLog.AsNoTracking().OrderBy(e => e.Id).ToListAsync();
        Assert.Multiple(() =>
        {
            Assert.That(entries.Select(e => e.Action), Is.EqualTo(new[]
            {
                AdminAuditAction.SpaceCreated,
                AdminAuditAction.SpaceRenamed,
            }));
            Assert.That(entries.Select(e => e.TargetId), Is.All.EqualTo(space.Id));
            Assert.That(entries[1].Details, Is.EqualTo("""{"before":"Garden","after":"Allotment"}"""));
        });
    }

    [Test]
    public async Task EditingAStatus_RecordsItBeforeAndAfter_AndAnEditThatChangesNothingRecordsNothing()
    {
        var doing = await _db.Statuses.AsNoTracking().SingleAsync(s => s.Id == _home.Doing);

        await _statuses.UpdateAsync(_admin.Id, doing.Id, "In progress", StatusCategory.Doing, doing.Color);
        await _statuses.UpdateAsync(_admin.Id, doing.Id, "In progress", StatusCategory.Doing, doing.Color);

        var entry = await SingleEntryAsync();
        Assert.Multiple(() =>
        {
            Assert.That(entry.Action, Is.EqualTo(AdminAuditAction.StatusUpdated));
            Assert.That(entry.TargetType, Is.EqualTo(AdminAuditTargetType.Status));
            Assert.That(entry.TargetName, Is.EqualTo("In progress"));
            Assert.That(entry.Details, Does.Contain("\"before\":{\"name\":\"Doing\""));
            Assert.That(entry.Details, Does.Contain("\"after\":{\"name\":\"In progress\""));
        });
    }

    [Test]
    public async Task ReorderingStatuses_IsRecordedAgainstTheSpace_WithTheOrderBeforeAndAfter()
    {
        var reversed = new List<Guid> { _home.Done, _home.Doing, _home.ToDo };

        await _statuses.ReorderAsync(_admin.Id, _home.Id, reversed);
        await _statuses.ReorderAsync(_admin.Id, _home.Id, reversed);

        var entry = await SingleEntryAsync();
        Assert.Multiple(() =>
        {
            Assert.That(entry.Action, Is.EqualTo(AdminAuditAction.StatusesReordered));
            Assert.That(entry.TargetType, Is.EqualTo(AdminAuditTargetType.Space));
            Assert.That(entry.TargetId, Is.EqualTo(_home.Id));
            Assert.That(entry.TargetName, Is.EqualTo("Home"));
            Assert.That(
                entry.Details,
                Is.EqualTo("""{"before":["To Do","Doing","Done"],"after":["Done","Doing","To Do"]}"""));
        });
    }

    [Test]
    public async Task DeletingAStatus_RecordsItAndItsReplacement()
    {
        await _statuses.DeleteAsync(_admin.Id, _home.Doing, _home.ToDo);

        var entry = await SingleEntryAsync();
        Assert.Multiple(() =>
        {
            Assert.That(entry.Action, Is.EqualTo(AdminAuditAction.StatusDeleted));
            Assert.That(entry.TargetId, Is.EqualTo(_home.Doing));
            Assert.That(entry.Details, Does.Contain($"\"replacementId\":\"{_home.ToDo}\""));
            Assert.That(entry.Details, Does.Contain("\"replacementName\":\"To Do\""));
        });
    }

    [Test]
    public async Task ARefusedLookupDelete_RecordsNothing()
    {
        Assert.ThrowsAsync<EntityNotFoundException>(() => _statuses.DeleteAsync(_admin.Id, _home.Doing, Guid.NewGuid()));

        Assert.That(await _db.AdminAuditLog.AnyAsync(), Is.False);
    }

    [Test]
    public async Task TypesAndPriorities_RecordUnderTheirOwnActions()
    {
        await _types.CreateAsync(_admin.Id, _home.Id, "Errand", "#00897b");
        await _priorities.CreateAsync(_admin.Id, _home.Id, "Someday");

        var entries = await _db.AdminAuditLog.AsNoTracking().OrderBy(e => e.Id).ToListAsync();
        Assert.Multiple(() =>
        {
            Assert.That(entries.Select(e => (e.Action, e.TargetType, e.TargetName)), Is.EqualTo(new[]
            {
                (AdminAuditAction.TypeCreated, AdminAuditTargetType.Type, "Errand"),
                (AdminAuditAction.PriorityCreated, AdminAuditTargetType.Priority, "Someday"),
            }));
            Assert.That(entries[0].Details, Does.Contain($"\"spaceId\":\"{_home.Id}\""));
        });
    }

    [Test]
    public async Task CustomFields_RecordTheirOptions_AndAReorderIsRecordedAgainstTheType()
    {
        var size = await _fields.CreateAsync(
            _admin.Id, _home.Task, "Size", CustomFieldKind.SingleSelect, ["Small", "Large"]);
        var cost = await _fields.CreateAsync(_admin.Id, _home.Task, "Cost", CustomFieldKind.Currency, []);

        await _fields.ReorderAsync(_admin.Id, _home.Task, [cost.Id, size.Id]);

        var entries = await _db.AdminAuditLog.AsNoTracking().OrderBy(e => e.Id).ToListAsync();
        Assert.Multiple(() =>
        {
            Assert.That(entries.Select(e => e.Action), Is.EqualTo(new[]
            {
                AdminAuditAction.CustomFieldCreated,
                AdminAuditAction.CustomFieldCreated,
                AdminAuditAction.CustomFieldsReordered,
            }));
            Assert.That(entries[0].Details, Does.Contain("\"options\":[\"Small\",\"Large\"]"));
            Assert.That(entries[2].TargetType, Is.EqualTo(AdminAuditTargetType.Type));
            Assert.That(entries[2].TargetId, Is.EqualTo(_home.Task));
        });
    }

    private static void AssertNoSecrets(AdminAuditEntry entry, params string[] secrets)
    {
        var recorded = string.Join(
            "|", entry.ActorUsername, entry.Action, entry.TargetType, entry.TargetName, entry.Details);
        foreach (var secret in secrets)
        {
            Assert.That(recorded, Does.Not.Contain(secret));
        }
    }

    private Task<AdminAuditEntry> SingleEntryAsync() => _db.AdminAuditLog.AsNoTracking().SingleAsync();

    private Task<List<string>> ActionsAsync() =>
        _db.AdminAuditLog.AsNoTracking().OrderBy(e => e.Id).Select(e => e.Action).ToListAsync();
}
