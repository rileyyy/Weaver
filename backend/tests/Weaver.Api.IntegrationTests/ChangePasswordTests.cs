using System.Net;
using Weaver.Api.Contracts;
using Weaver.Domain;

namespace Weaver.Api.IntegrationTests;

[TestFixture]
public class ChangePasswordTests
{
    private const string NewPassword = "a brand new integration passphrase";

    [Test]
    public async Task ChangingOwnPassword_SignsOutEverySession_AndReturnsAFreshOne()
    {
        var (client, first) = await ApiClient.SignedInAsync();
        var (_, second) = await ApiClient.SignInAsync(first.User.Username, ApiClient.Password);

        var changed = await (await client.PostJsonAsync(
                "/api/auth/password",
                new ChangePasswordRequest(ApiClient.Password, NewPassword)))
            .ReadAsync<AuthResponse>();

        var refreshFirst = await Refresh(first.RefreshToken);
        var refreshSecond = await Refresh(second.RefreshToken);
        var refreshChanged = await Refresh(changed.RefreshToken);
        var oldLogin = await Login(first.User.Username, ApiClient.Password);
        var newLogin = await Login(first.User.Username, NewPassword);

        Assert.Multiple(() =>
        {
            Assert.That(changed.User.Id, Is.EqualTo(first.User.Id));
            Assert.That(refreshFirst.StatusCode, Is.EqualTo(HttpStatusCode.Unauthorized));
            Assert.That(refreshSecond.StatusCode, Is.EqualTo(HttpStatusCode.Unauthorized));
            Assert.That(refreshChanged.StatusCode, Is.EqualTo(HttpStatusCode.OK));
            Assert.That(oldLogin.StatusCode, Is.EqualTo(HttpStatusCode.Unauthorized));
            Assert.That(newLogin.StatusCode, Is.EqualTo(HttpStatusCode.OK));
        });
    }

    // Not a 401: clients take a 401 to mean their session ended and sign out.
    [Test]
    public async Task AWrongCurrentPassword_Returns400_AndLeavesThePasswordAlone()
    {
        var (client, auth) = await ApiClient.SignedInAsync();

        var response = await client.PostJsonAsync(
            "/api/auth/password",
            new ChangePasswordRequest("not the current password", NewPassword));
        var login = await Login(auth.User.Username, ApiClient.Password);

        Assert.Multiple(() =>
        {
            Assert.That(response.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
            Assert.That(response.Content.Headers.ContentType?.MediaType, Is.EqualTo("application/problem+json"));
            Assert.That(login.StatusCode, Is.EqualTo(HttpStatusCode.OK));
        });
    }

    [Test]
    public async Task ANewPasswordThePolicyRefuses_Returns400()
    {
        var (client, _) = await ApiClient.SignedInAsync();

        var response = await client.PostJsonAsync("/api/auth/password", new ChangePasswordRequest(ApiClient.Password, "short"));

        Assert.That(response.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
    }

    [Test]
    public async Task AnAgent_CantSetItselfAPassword()
    {
        var (agent, _) = await ApiClient.SignedInAgentAsync(ApiKeyScope.ReadWrite);

        var response = await agent.PostJsonAsync("/api/auth/password", new ChangePasswordRequest("anything at all", NewPassword));

        Assert.That(response.StatusCode, Is.EqualTo(HttpStatusCode.Conflict));
    }

    [Test]
    public async Task WithoutSigningIn_Returns401()
    {
        var response = await ApiClient.Anonymous().PostJsonAsync(
            "/api/auth/password",
            new ChangePasswordRequest(ApiClient.Password, NewPassword));

        Assert.That(response.StatusCode, Is.EqualTo(HttpStatusCode.Unauthorized));
    }

    private static Task<HttpResponseMessage> Refresh(string refreshToken) =>
        ApiClient.Anonymous().PostJsonAsync("/api/auth/refresh", new RefreshRequest(refreshToken));

    private static Task<HttpResponseMessage> Login(string username, string password) =>
        ApiClient.Anonymous().PostJsonAsync("/api/auth/login", new LoginRequest(username, password));
}
