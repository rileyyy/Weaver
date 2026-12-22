using Microsoft.EntityFrameworkCore;
using Weaver.Application.Persistence;
using Weaver.Domain;

namespace Weaver.Application.Services;

public class ServerSettingsService(IWeaverDbContext db, IAdminAuthorizer admins) : IServerSettingsService
{
    private readonly IWeaverDbContext _db = db;
    private readonly IAdminAuthorizer _admins = admins;
    private readonly AdminAuditRecorder _audit = new AdminAuditRecorder(db);

    public Task<ServerSettings> GetAsync(CancellationToken ct = default) =>
        _db.ServerSettings.AsNoTracking().SingleAsync(ct);

    public Task<ServerSettings> SetTimeZoneAsync(Guid actorUserId, string timeZoneId, CancellationToken ct = default) =>
        ChangeAsync(
            actorUserId,
            AdminAuditAction.ServerTimeZoneChanged,
            settings => settings.TimeZoneId,
            settings => settings.SetTimeZone(timeZoneId),
            ct);

    public Task<ServerSettings> SetTrashRetentionAsync(Guid actorUserId, int days, CancellationToken ct = default) =>
        ChangeAsync(
            actorUserId,
            AdminAuditAction.ServerTrashRetentionChanged,
            settings => settings.TrashRetentionDays,
            settings => settings.SetTrashRetention(days),
            ct);

    private async Task<ServerSettings> ChangeAsync<TValue>(
        Guid actorUserId,
        string auditAction,
        Func<ServerSettings, TValue> read,
        Action<ServerSettings> change,
        CancellationToken ct)
    {
        var admin = await _admins.EnsureAdminAsync(actorUserId, ct);

        var settings = await _db.ServerSettings.SingleAsync(ct);
        var before = read(settings);
        change(settings);
        var after = read(settings);
        if (!EqualityComparer<TValue>.Default.Equals(before, after))
        {
            _audit.Record(admin, auditAction, AdminAuditTarget.ServerSettings, AdminAuditRecorder.Change(before, after));
        }

        await _db.SaveChangesAsync(ct);
        return settings;
    }
}
