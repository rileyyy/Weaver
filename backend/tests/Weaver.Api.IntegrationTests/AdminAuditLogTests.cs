using System.Net;
using Weaver.Api.Contracts;
using Weaver.Domain;

namespace Weaver.Api.IntegrationTests;

/// <summary>
/// The admin audit log against Postgres: an admin change is read back from the endpoint with its
/// details as JSON, a refused change leaves nothing, and only admins may read it.
/// </summary>
[TestFixture]
public class AdminAuditLogTests
{
    [Test]
    public async Task AnAdminsChange_IsListedWithItsDetails_AndTheFiltersNarrowIt()
    {
        var (admin, adminAuth) = await ApiClient.SignedInAdminAsync();
        var spaceName = $"Audit {Guid.NewGuid():N}"[..20];

        var created = await (await admin.PostJsonAsync("/api/spaces", new SpaceNameRequest(spaceName))).ReadAsync<SpaceDto>();

        var page = await (await admin.GetAsync(
                $"/api/admin/audit-log?actorId={adminAuth.User.Id}&action={AdminAuditAction.SpaceCreated}"))
            .ReadAsync<AdminAuditPageDto>();
        var entry = page.Entries.Single();
        var otherAction = await (await admin.GetAsync(
                $"/api/admin/audit-log?actorId={adminAuth.User.Id}&action={AdminAuditAction.UserCreated}"))
            .ReadAsync<AdminAuditPageDto>();

        Assert.Multiple(() =>
        {
            Assert.That(entry.ActorUserId, Is.EqualTo(adminAuth.User.Id));
            Assert.That(entry.ActorUsername, Is.EqualTo(adminAuth.User.Username));
            Assert.That(entry.TargetType, Is.EqualTo(AdminAuditTargetType.Space));
            Assert.That(entry.TargetId, Is.EqualTo(created.Id));
            Assert.That(entry.TargetName, Is.EqualTo(spaceName));
            Assert.That(entry.Details!.Value.GetProperty("name").GetString(), Is.EqualTo(spaceName));
            Assert.That(otherAction.Entries, Is.Empty);
        });
    }

    [Test]
    public async Task ARefusedChange_RecordsNothing()
    {
        var (admin, adminAuth) = await ApiClient.SignedInAdminAsync();

        var response = await admin.PutJsonAsync($"/api/admin/users/{adminAuth.User.Id}/active", new SetUserActiveRequest(false));
        var page = await (await admin.GetAsync($"/api/admin/audit-log?actorId={adminAuth.User.Id}"))
            .ReadAsync<AdminAuditPageDto>();

        Assert.Multiple(() =>
        {
            Assert.That(response.StatusCode, Is.EqualTo(HttpStatusCode.Conflict));
            Assert.That(page.Entries, Is.Empty);
        });
    }

    [Test]
    public async Task TheAuditLog_IsRefusedToNonAdminsAndAgents()
    {
        var (human, _) = await ApiClient.SignedInAsync();
        var (agentClient, _) = await ApiClient.SignedInAgentAsync(ApiKeyScope.ReadWrite);

        var fromHuman = await human.GetAsync("/api/admin/audit-log");
        var fromAgent = await agentClient.GetAsync("/api/admin/audit-log");

        Assert.Multiple(() =>
        {
            Assert.That(fromHuman.StatusCode, Is.EqualTo(HttpStatusCode.Forbidden));
            Assert.That(fromAgent.StatusCode, Is.EqualTo(HttpStatusCode.Forbidden));
        });
    }

    [Test]
    public async Task TheAuditLog_IsRefusedWithoutSigningIn()
    {
        var response = await ApiClient.Anonymous().GetAsync("/api/admin/audit-log");

        Assert.That(response.StatusCode, Is.EqualTo(HttpStatusCode.Unauthorized));
    }
}
