using Microsoft.AspNetCore.Mvc;
using Weaver.Api.Contracts;
using Weaver.Application.Services;

namespace Weaver.Api.Controllers;

/// <summary>The admin audit log, read-only and for administrators (ADR-0011).</summary>
[ApiController]
[Route("api/admin/audit-log")]
// The bearer challenge has no body.
[ProducesResponseType(StatusCodes.Status401Unauthorized)]
[ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
[ProducesResponseType<ProblemDetails>(StatusCodes.Status403Forbidden, "application/problem+json")]
public class AdminAuditLogController(IAdminAuditLogService auditLog) : ControllerBase
{
    private readonly IAdminAuditLogService _auditLog = auditLog;

    /// <summary>Entries newest first, optionally only one admin's (<c>actorId</c>) or one action's.</summary>
    [HttpGet]
    public async Task<ActionResult<AdminAuditPageDto>> List(
        [FromQuery] Guid? actorId = null,
        [FromQuery] string? action = null,
        [FromQuery] int offset = 0,
        [FromQuery] int limit = AdminAuditLogService.DefaultPageSize)
    {
        var page = await _auditLog.ListAsync(actorId, action, offset, limit);
        return Ok(AdminAuditPageDto.FromPage(page));
    }
}
