namespace Weaver.Domain.Exceptions;

/// <summary>
/// A signed-in user's own password change didn't pass the current-password check. Unlike
/// <see cref="InvalidCredentialsException"/> this is a validation error, not a 401: the request's
/// token is valid, and clients treat a 401 as their session having ended. The caller is already
/// signed in as the account, so saying it's locked out tells them nothing they couldn't learn.
/// </summary>
public class CurrentPasswordRejectedException : DomainException
{
    private CurrentPasswordRejectedException(string message)
        : base(DomainErrorKind.Validation, message)
    {
    }

    public static CurrentPasswordRejectedException Incorrect() => new("The current password is incorrect.");

    public static CurrentPasswordRejectedException LockedOut() =>
        new("Too many wrong passwords. Wait a few minutes and try again.");
}
