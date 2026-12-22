using Weaver.Application.Services;

namespace Weaver.Api.Contracts;

/// <summary>One page of the admin audit log, newest first. <see cref="NextOffset"/> is null on the last page.</summary>
public record AdminAuditPageDto(IReadOnlyList<AdminAuditEntryDto> Entries, int? NextOffset)
{
    public static AdminAuditPageDto FromPage(AdminAuditPage page) => new(
        page.Entries.Select(AdminAuditEntryDto.FromEntity).ToList(),
        page.NextOffset);
}
