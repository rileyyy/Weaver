using Microsoft.EntityFrameworkCore;
using Weaver.Application.Auth;
using Weaver.Application.Persistence;

namespace Weaver.Application.Services;

public class AdminAuditLogService(IWeaverDbContext db, IAdminAuthorizer admins, ICallerContext caller) : IAdminAuditLogService
{
    public const int DefaultPageSize = 50;
    public const int MaxPageSize = 200;

    private readonly IWeaverDbContext _db = db;
    private readonly IAdminAuthorizer _admins = admins;
    private readonly ICallerContext _caller = caller;

    public async Task<AdminAuditPage> ListAsync(
        Guid? actorUserId,
        string? action,
        int offset,
        int limit,
        CancellationToken ct = default)
    {
        PagingGuard.EnsureValid(offset, limit, MaxPageSize);

        await _admins.EnsureAdminAsync(_caller.Current.AccountId, ct);

        var entries = _db.AdminAuditLog.AsNoTracking();
        if (actorUserId is { } actor)
        {
            entries = entries.Where(e => e.ActorUserId == actor);
        }

        if (!string.IsNullOrWhiteSpace(action))
        {
            var trimmed = action.Trim();
            entries = entries.Where(e => e.Action == trimmed);
        }

        // By id, not timestamp: entries saved together share one. One extra entry says whether
        // another page follows.
        var page = await entries
            .OrderByDescending(e => e.Id)
            .Skip(offset)
            .Take(limit + 1)
            .ToListAsync(ct);

        return new AdminAuditPage(page.Take(limit).ToList(), page.Count > limit ? offset + limit : null);
    }
}
