using Weaver.Domain;

namespace Weaver.Application.Services;

/// <summary>
/// One page of audit log entries, newest first. <see cref="NextOffset"/> is the offset the next
/// page starts at, null when this is the last.
/// </summary>
public sealed record AdminAuditPage(IReadOnlyList<AdminAuditEntry> Entries, int? NextOffset);
