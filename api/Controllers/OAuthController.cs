using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using WeCollab.Api.Data;
using WeCollab.Api.Services;

namespace WeCollab.Api.Controllers;

public record DevConsentRequest(string State, string? Email, string? FirstName, string? LastName, string? Username);
public record CompletePendingRequest(string Pending, string Email);

/// <summary>Sign in / sign up / account linking with Google, Apple and Instagram (OAuth 2.0 authorization code flow).</summary>
[Route("api/auth/oauth")]
public class OAuthController(AppDbContext db, ExternalAuthService ext, IWebHostEnvironment env, ILogger<OAuthController> log) : AppController(db)
{
    private const string NonceCookie = "wc_oauth_nonce";

    [AllowAnonymous, HttpGet("providers")]
    public IActionResult ProvidersList() => Ok(Providers.All.Select(p => new
    {
        id = p, name = Providers.Display(p), enabled = ext.IsAvailable(p), dev = ext.UsesDevStub(p),
    }));

    private string Begin(string provider, string mode, Guid? userId, string? returnTo, string? challenge = null)
    {
        if (!Providers.All.Contains(provider)) throw new ExternalAuthException("Unknown sign-in provider");
        var nonce = Convert.ToHexString(System.Security.Cryptography.RandomNumberGenerator.GetBytes(16)).ToLowerInvariant();
        // Bind the state to this browser so a stolen callback URL can't be replayed elsewhere.
        // Apple posts the callback cross-site, which needs SameSite=None (and therefore HTTPS).
        Response.Cookies.Append(NonceCookie, nonce, new CookieOptions
        {
            HttpOnly = true, Secure = Request.IsHttps, SameSite = Request.IsHttps ? SameSiteMode.None : SameSiteMode.Lax,
            MaxAge = TimeSpan.FromMinutes(15), Path = "/api/auth/oauth",
        });
        var state = ext.ProtectState(new OAuthState(provider, mode, userId, ExternalAuthService.SafeReturnTo(returnTo), nonce, challenge));
        return ext.AuthorizeUrl(provider, state, nonce);
    }

    [AllowAnonymous, HttpGet("{provider}/start")]
    public IActionResult Start(string provider, [FromQuery] string? returnTo, [FromQuery] string? client, [FromQuery] string? challenge)
    {
        if (client == "mobile")
        {
            try
            {
                // The creator app only offers Instagram for now.
                if (provider != Providers.Instagram || !ExternalAuthService.IsChallenge(challenge)) throw new ExternalAuthException("Invalid sign-in request");
                return Redirect(Begin(provider, "mobile", null, null, challenge));
            }
            catch (ExternalAuthException e) { return Redirect(ErrorUrl(e.Message, mobile: true)); }
        }
        try { return Redirect(Begin(provider, "login", null, returnTo)); }
        catch (ExternalAuthException e) { return Redirect(ErrorUrl(e.Message)); }
    }

    /// <summary>Returns the URL that connects a provider to the signed-in account.</summary>
    [HttpPost("{provider}/link")]
    public IActionResult Link(string provider)
    {
        try { return Ok(new { url = Begin(provider, "link", UserId, "/app/settings") }); }
        catch (ExternalAuthException e) { return BadRequest(new { message = e.Message }); }
    }

    [AllowAnonymous, HttpGet("{provider}/callback"), HttpPost("{provider}/callback")]
    [IgnoreAntiforgeryToken]
    public async Task<IActionResult> Callback(string provider, CancellationToken ct)
    {
        var form = Request.HasFormContentType ? await Request.ReadFormAsync(ct) : null;
        string? Get(string k) => form?[k].FirstOrDefault() ?? Request.Query[k].FirstOrDefault();
        var mobile = false;
        try
        {
            var err = Get("error");
            OAuthState? state = null;
            // Read the state first: it says whether a failure goes back to the website or to the app.
            try { state = ext.UnprotectState(Get("state")); mobile = state.Mode == "mobile"; }
            catch (ExternalAuthException) when (err != null) { }
            if (err != null) throw new ExternalAuthException(err is "access_denied" or "user_cancelled_authorize" ? "Sign-in was cancelled" : "The provider returned an error");
            if (state!.Provider != provider || Request.Cookies[NonceCookie] != state.Nonce)
                throw new ExternalAuthException("Your sign-in session expired. Please try again.");
            var code = Get("code") ?? throw new ExternalAuthException("Sign-in was cancelled");
            var identity = await ext.ExchangeAsync(provider, code, state.Nonce, Get("user"), ct);
            return Redirect(await FinishAsync(state, identity, ct));
        }
        catch (ExternalAuthException e) { return Redirect(ErrorUrl(e.Message, mobile)); }
        catch (Exception e)
        {
            log.LogError(e, "OAuth callback failed for {Provider}", provider);
            return Redirect(ErrorUrl("Something went wrong while signing in. Please try again.", mobile));
        }
        finally { Response.Cookies.Delete(NonceCookie, new CookieOptions { Path = "/api/auth/oauth" }); }
    }

    /// <summary>Development-only consent stub used when a provider has no credentials configured.</summary>
    [AllowAnonymous, HttpPost("{provider}/dev")]
    public async Task<IActionResult> Dev(string provider, DevConsentRequest req, CancellationToken ct)
    {
        if (!ext.UsesDevStub(provider)) return NotFound();
        try
        {
            var state = ext.UnprotectState(req.State);
            if (state.Provider != provider || Request.Cookies[NonceCookie] != state.Nonce)
                throw new ExternalAuthException("Your sign-in session expired. Please try again.");
            string? mail = provider == Providers.Instagram ? null : req.Email?.Trim().ToLowerInvariant();
            if (provider != Providers.Instagram && (mail == null || !mail.Contains('@'))) throw new ExternalAuthException("Enter a valid email address");
            var username = req.Username?.Trim().TrimStart('@');
            if (provider == Providers.Instagram && string.IsNullOrWhiteSpace(username)) throw new ExternalAuthException("Enter your Instagram username");
            var key = $"dev-{(mail ?? username)!.ToLowerInvariant()}";
            var identity = new ExternalIdentity(provider, key, mail, mail != null, req.FirstName, req.LastName, username, null);
            var url = await FinishAsync(state, identity, ct);
            Response.Cookies.Delete(NonceCookie, new CookieOptions { Path = "/api/auth/oauth" });
            return Ok(new { redirect = url });
        }
        catch (ExternalAuthException e) { return BadRequest(new { message = e.Message }); }
    }

    private async Task<string> FinishAsync(OAuthState state, ExternalIdentity identity, CancellationToken ct)
    {
        if (state.Mode == "mobile") return ext.MobileTicketUrl(identity, state.Challenge!);
        var outcome = await ext.CompleteAsync(state, identity, ct);
        var b = ext.BaseUrl;
        return outcome switch
        {
            ExternalAuthService.Linked => $"{b}/app/settings?linked={state.Provider}",
            ExternalAuthService.SignedIn s => $"{b}/auth/callback#token={Uri.EscapeDataString(ext.Token(s.User))}&new={(s.IsNew ? 1 : 0)}&returnTo={Uri.EscapeDataString(state.ReturnTo)}",
            ExternalAuthService.NeedsEmail n => $"{b}/auth/callback#pending={Uri.EscapeDataString(n.PendingToken)}&provider={state.Provider}&username={Uri.EscapeDataString(n.Username ?? "")}",
            _ => ErrorUrl("Unexpected sign-in result"),
        };
    }

    private string ErrorUrl(string message, bool mobile = false) => mobile
        ? $"{ExternalAuthService.MobileCallback}?error={Uri.EscapeDataString(message)}"
        : $"{ext.BaseUrl}/auth/callback#error={Uri.EscapeDataString(message)}";

    /// <summary>Finishes an Instagram sign-up by collecting the email address Instagram doesn't provide.</summary>
    [AllowAnonymous, HttpPost("complete")]
    public async Task<IActionResult> Complete(CompletePendingRequest req, CancellationToken ct)
    {
        try
        {
            var (user, code) = await ext.CompletePendingAsync(req.Pending, req.Email, ct);
            return Ok(new { token = ext.Token(user), devCode = env.IsDevelopment() ? code : null });
        }
        catch (ExternalAuthException e) { return BadRequest(new { message = e.Message }); }
    }
}

[Route("api/account/logins")]
public class LoginsController(AppDbContext db) : AppController(db)
{
    [HttpDelete("{provider}")]
    public async Task<IActionResult> Unlink(string provider)
    {
        var user = await Db.Users.Include(u => u.Logins).FirstOrDefaultAsync(u => u.Id == UserId);
        if (user == null) return Unauthorized();
        var login = user.Logins.FirstOrDefault(l => l.Provider == provider);
        if (login == null) return NotFound();
        // Never leave an account without a way to sign in.
        if (string.IsNullOrEmpty(user.PasswordHash) && user.Logins.Count == 1)
            return BadRequest(new { message = $"Set a password before disconnecting {Providers.Display(provider)}" });
        Db.UserLogins.Remove(login);
        user.UpdatedAt = DateTime.UtcNow;
        await Db.SaveChangesAsync();
        return Ok(await UserResultAsync(user));
    }
}
