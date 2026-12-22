namespace Weaver.Domain;

/// <summary>
/// One change an administrator made through an admin-only operation: who, what, to which
/// target, and the relevant before and after values. The actor's and target's names are copied
/// in when the entry is written, so the entry still reads after either is renamed or deleted.
/// Append-only, like <see cref="WorkItemHistoryEntry"/>. Details never hold a password, an API
/// key or a token.
/// </summary>
public class AdminAuditEntry : IHasCreatedAt
{
    public const int ActionMaxLength = 64;
    public const int TargetTypeMaxLength = 32;
    public const int TargetNameMaxLength = 200;

    /// <summary>For EF Core.</summary>
    private AdminAuditEntry()
    {
        ActorUsername = string.Empty;
        Action = string.Empty;
        TargetType = string.Empty;
    }

    /// <summary>Database-generated and increasing, so it orders entries saved in the same instant.</summary>
    public long Id { get; private set; }

    public DateTimeOffset CreatedAtUtc { get; private set; }

    /// <summary>No foreign key: the entry outlives the account.</summary>
    public Guid ActorUserId { get; private set; }

    public string ActorUsername { get; private set; }

    /// <summary>An <see cref="AdminAuditAction"/> code.</summary>
    public string Action { get; private set; }

    /// <summary>An <see cref="AdminAuditTargetType"/> code.</summary>
    public string TargetType { get; private set; }

    /// <summary>Null for a target without an id, such as the server settings.</summary>
    public Guid? TargetId { get; private set; }

    public string? TargetName { get; private set; }

    /// <summary>A small JSON object of the values the action changed, or null.</summary>
    public string? Details { get; private set; }

    public static AdminAuditEntry Record(
        Guid actorUserId,
        string actorUsername,
        string action,
        string targetType,
        Guid? targetId,
        string? targetName,
        string? detailsJson) => new()
        {
            ActorUserId = actorUserId,
            ActorUsername = actorUsername,
            Action = action,
            TargetType = targetType,
            TargetId = targetId,
            TargetName = Truncate(targetName, TargetNameMaxLength),
            Details = detailsJson,
        };

    private static string? Truncate(string? text, int maxLength) =>
        text is null || text.Length <= maxLength ? text : text[..maxLength];
}
