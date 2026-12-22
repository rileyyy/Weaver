using Weaver.Domain;

namespace Weaver.Application.Services;

/// <summary>What an admin action changed, as an <see cref="AdminAuditEntry"/> names it.</summary>
internal sealed record AdminAuditTarget(string Type, Guid? Id, string? Name)
{
    public static AdminAuditTarget ServerSettings { get; } = new(AdminAuditTargetType.ServerSettings, null, null);

    public static AdminAuditTarget Account(User account) =>
        new(AdminAuditTargetType.ForAccount(account.Kind), account.Id, account.Username);

    public static AdminAuditTarget Space(Space space) => new(AdminAuditTargetType.Space, space.Id, space.Name);
}
