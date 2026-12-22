using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;
using Weaver.Api.Auth;
using Weaver.Api.Contracts;
using Weaver.Api.RateLimiting;
using Weaver.Application.Services;

namespace Weaver.Api.Controllers;

[ApiController]
[Route("api/auth")]
[ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
[ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized, "application/problem+json")]
[ProducesResponseType<ProblemDetails>(StatusCodes.Status429TooManyRequests, "application/problem+json")]
public class AuthController(IAuthService auth) : ControllerBase
{
    private readonly IAuthService _auth = auth;

    [HttpPost("login")]
    [AllowAnonymous]
    [EnableRateLimiting(AuthRateLimiting.PolicyName)]
    public async Task<ActionResult<AuthResponse>> Login(LoginRequest request)
    {
        var result = await _auth.LoginAsync(request.Username, request.Password);
        return Ok(AuthResponse.FromResult(result));
    }

    [HttpPost("refresh")]
    [AllowAnonymous]
    [EnableRateLimiting(AuthRateLimiting.PolicyName)]
    public async Task<ActionResult<AuthResponse>> Refresh(RefreshRequest request)
    {
        var result = await _auth.RefreshAsync(request.RefreshToken);
        return Ok(AuthResponse.FromResult(result));
    }

    [HttpPost("logout")]
    [AllowAnonymous]
    [EnableRateLimiting(AuthRateLimiting.PolicyName)]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    public async Task<IActionResult> Logout(LogoutRequest request)
    {
        await _auth.LogoutAsync(request.RefreshToken);
        return NoContent();
    }

    /// <summary>
    /// Changes the signed-in user's own password. Every existing session is signed out, so the
    /// response carries a fresh token pair for the caller to replace theirs with. Authenticated
    /// through the app-wide fallback policy, as <see cref="Me"/> is.
    /// </summary>
    [HttpPost("password")]
    [EnableRateLimiting(AuthRateLimiting.PolicyName)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict, "application/problem+json")]
    public async Task<ActionResult<AuthResponse>> ChangePassword(ChangePasswordRequest request)
    {
        var result = await _auth.ChangePasswordAsync(User.GetUserId(), request.CurrentPassword, request.NewPassword);
        return Ok(AuthResponse.FromResult(result));
    }

    /// <summary>
    /// The currently authenticated user, resolved from the access token —
    /// lets a client confirm a cached/refreshed token is still valid and
    /// know who it belongs to without decoding the JWT itself. Relies on
    /// the app-wide fallback policy (see Program.cs) rather than its own
    /// [Authorize], since a controller-level [AllowAnonymous] would
    /// otherwise win over one here — see ASP0026.
    /// </summary>
    [HttpGet("me")]
    public async Task<ActionResult<UserDto>> Me([FromServices] IUserService users)
    {
        var user = await users.GetByIdAsync(User.GetUserId());
        return user is null ? NotFound() : Ok(UserDto.FromEntity(user));
    }
}
