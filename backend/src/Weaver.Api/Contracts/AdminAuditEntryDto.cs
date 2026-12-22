using System.Text.Json;
using Weaver.Domain;

namespace Weaver.Api.Contracts;

/// <summary>
/// One admin action. <see cref="Action"/> is an <see cref="AdminAuditAction"/> code and
/// <see cref="TargetType"/> an <see cref="AdminAuditTargetType"/> code. The actor's and target's
/// names are as they were when the action was taken. <see cref="Details"/> is a small JSON object
/// of what changed (often <c>{ "before", "after" }</c>), or null.
/// </summary>
public record AdminAuditEntryDto(
    long Id,
    DateTimeOffset CreatedAtUtc,
    Guid ActorUserId,
    string ActorUsername,
    string Action,
    string TargetType,
    Guid? TargetId,
    string? TargetName,
    JsonElement? Details)
{
    public static AdminAuditEntryDto FromEntity(AdminAuditEntry entry) => new(
        entry.Id,
        entry.CreatedAtUtc,
        entry.ActorUserId,
        entry.ActorUsername,
        entry.Action,
        entry.TargetType,
        entry.TargetId,
        entry.TargetName,
        entry.Details is null ? null : JsonSerializer.Deserialize<JsonElement>(entry.Details));
}
