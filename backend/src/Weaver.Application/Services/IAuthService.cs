namespace Weaver.Application.Services;

public interface IAuthService
{
    Task<AuthResult> LoginAsync(string username, string password, CancellationToken ct = default);

    Task<AuthResult> RefreshAsync(string refreshToken, CancellationToken ct = default);

    Task LogoutAsync(string refreshToken, CancellationToken ct = default);

    /// <summary>
    /// A signed-in human changing their own password. A wrong current password counts toward
    /// lockout like a failed login. On success every session, the caller's included, is signed
    /// out, and the result is a fresh session for the caller to continue with: an access token
    /// doesn't say which refresh token it came with, so the caller's own can't be singled out.
    /// </summary>
    Task<AuthResult> ChangePasswordAsync(
        Guid userId,
        string currentPassword,
        string newPassword,
        CancellationToken ct = default);
}
