using Microsoft.EntityFrameworkCore;
using Weaver.Application.Persistence;

namespace Weaver.Application.Services;

internal static class UserSessions
{
    /// <summary>
    /// Signs the user out everywhere by revoking their refresh tokens; the caller saves. An access
    /// token already issued stays valid until it expires (at most <c>JwtOptions.AccessTokenLifetime</c>),
    /// as after a normal logout.
    /// </summary>
    public static async Task RevokeAllAsync(IWeaverDbContext db, Guid userId, DateTimeOffset now, CancellationToken ct)
    {
        var active = await db.RefreshTokens
            .Where(t => t.UserId == userId && t.RevokedAtUtc == null)
            .ToListAsync(ct);
        foreach (var token in active)
        {
            token.Revoke(now);
        }
    }
}
