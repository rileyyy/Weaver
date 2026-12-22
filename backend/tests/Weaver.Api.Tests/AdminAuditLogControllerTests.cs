using Microsoft.AspNetCore.Mvc;
using Moq;
using Weaver.Api.Contracts;
using Weaver.Api.Controllers;
using Weaver.Application.Services;
using Weaver.Domain;

namespace Weaver.Api.Tests;

[TestFixture]
public class AdminAuditLogControllerTests
{
    private Mock<IAdminAuditLogService> _auditLog = null!;
    private AdminAuditLogController _controller = null!;

    [SetUp]
    public void SetUp()
    {
        _auditLog = new Mock<IAdminAuditLogService>(MockBehavior.Strict);
        _controller = new AdminAuditLogController(_auditLog.Object);
    }

    [Test]
    public async Task List_PassesTheFiltersAndPage_AndReturnsDetailsAsJson()
    {
        var actorId = Guid.NewGuid();
        var targetId = Guid.NewGuid();
        var entry = AdminAuditEntry.Record(
            actorId,
            "admin",
            AdminAuditAction.UserRenamed,
            AdminAuditTargetType.User,
            targetId,
            "Morgan",
            """{"before":"member","after":"Morgan"}""");
        _auditLog.Setup(s => s.ListAsync(actorId, AdminAuditAction.UserRenamed, 50, 25, It.IsAny<CancellationToken>()))
            .ReturnsAsync(new AdminAuditPage([entry], 75));

        var result = await _controller.List(actorId, AdminAuditAction.UserRenamed, offset: 50, limit: 25);

        var page = (AdminAuditPageDto)((OkObjectResult)result.Result!).Value!;
        var dto = page.Entries.Single();
        Assert.Multiple(() =>
        {
            Assert.That(page.NextOffset, Is.EqualTo(75));
            Assert.That(dto.ActorUsername, Is.EqualTo("admin"));
            Assert.That(dto.Action, Is.EqualTo(AdminAuditAction.UserRenamed));
            Assert.That((dto.TargetType, dto.TargetId, dto.TargetName), Is.EqualTo((AdminAuditTargetType.User, (Guid?)targetId, "Morgan")));
            Assert.That(dto.Details!.Value.GetProperty("after").GetString(), Is.EqualTo("Morgan"));
        });
    }

    [Test]
    public async Task List_WithoutDetails_ReturnsNullDetails()
    {
        var entry = AdminAuditEntry.Record(
            Guid.NewGuid(), "admin", AdminAuditAction.UserUnlocked, AdminAuditTargetType.User, Guid.NewGuid(), "member", null);
        _auditLog.Setup(s => s.ListAsync(null, null, 0, AdminAuditLogService.DefaultPageSize, It.IsAny<CancellationToken>()))
            .ReturnsAsync(new AdminAuditPage([entry], null));

        var result = await _controller.List();

        var page = (AdminAuditPageDto)((OkObjectResult)result.Result!).Value!;
        Assert.That(page.Entries.Single().Details, Is.Null);
    }
}
