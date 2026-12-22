using Weaver.Application.Persistence;
using Weaver.Domain;

namespace Weaver.Application.Services;

/// <summary>
/// Adds audit log entries to the context without saving, so each is saved with the admin change
/// it describes: a change that fails or is refused records nothing (ADR-0011). Every admin
/// write records through this, after <see cref="IAdminAuthorizer"/> has named the admin.
/// </summary>
/// <remarks>
/// Details are serialised as given, so callers pass only the values worth keeping: never a
/// password, an API key or a token.
/// </remarks>
internal sealed class AdminAuditRecorder(IWeaverDbContext db)
{
    private readonly IWeaverDbContext _db = db;

    public void Record(AdminActor actor, string action, AdminAuditTarget target, object? details = null) =>
        _db.AdminAuditLog.Add(AdminAuditEntry.Record(
            actor.Id, actor.Username, action, target.Type, target.Id, target.Name, HistoryJson.Serialize(details)));

    /// <summary>The usual details of a change: the value before and after, in the API's shape.</summary>
    public static object Change(object? before, object? after) => new { before, after };
}
