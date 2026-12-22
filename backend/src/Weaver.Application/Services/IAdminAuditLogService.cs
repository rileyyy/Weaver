using Weaver.Domain;

namespace Weaver.Application.Services;

/// <summary>
/// Reads the admin audit log (ADR-0011). There's deliberately nothing to change or remove an
/// entry. Refused unless the caller is an active admin.
/// </summary>
public interface IAdminAuditLogService
{
    /// <summary>
    /// Entries newest first, optionally only one admin's or one <see cref="AdminAuditAction"/>'s.
    /// <paramref name="limit"/> is 1 to <see cref="AdminAuditLogService.MaxPageSize"/>.
    /// </summary>
    Task<AdminAuditPage> ListAsync(
        Guid? actorUserId,
        string? action,
        int offset,
        int limit,
        CancellationToken ct = default);
}
