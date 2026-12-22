namespace Weaver.Application.Services;

/// <summary>
/// An administrator who has just passed <see cref="IAdminAuthorizer.EnsureAdminAsync"/>, as the
/// audit log names them. Only the authorizer makes one, so an audit entry can't be written for
/// someone who wasn't checked.
/// </summary>
public sealed record AdminActor(Guid Id, string Username);
