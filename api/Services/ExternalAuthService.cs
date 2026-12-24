using System.IdentityModel.Tokens.Jwt;
using System.Net.Http.Json;
using System.Security.Cryptography;
using System.Text.Json;
using System.Text.Json.Serialization;
using Microsoft.AspNetCore.DataProtection;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.Protocols;
using Microsoft.IdentityModel.Protocols.OpenIdConnect;
using Microsoft.IdentityModel.Tokens;
using WeCollab.Api.Data;
using WeCollab.Api.Domain;

namespace WeCollab.Api.Services;

public class ProviderOptions
{
    public string? ClientId { get; set; }
    public string? ClientSecret { get; set; }
    /// <summary>Apple only: developer team id.</summary>
    public string? TeamId { get; set; }
    /// <summary>Apple only: key id of the Sign in with Apple private key.</summary>
    public string? KeyId { get; set; }
    /// <summary>Apple only: contents of the .p8 private key.</summary>
    public string? PrivateKey { get; set; }
    /// <summary>Instagram only: Facebook Login for Business configuration id. When set, sign-in uses Meta's Unified login with the main Meta app id and secret.</summary>
    public string? ConfigId { get; set; }
}

public class ExternalAuthOptions
{
    /// <summary>Public origin the browser uses (frontend + /api proxy), e.g. https://wecollab.az.</summary>
    public string PublicBaseUrl { get; set; } = "http://localhost:5173";
    /// <summary>Allow the built-in consent stub for providers without credentials (development only).</summary>
    public bool DevStub { get; set; }
    public ProviderOptions Google { get; set; } = new();
    public ProviderOptions Apple { get; set; } = new();
    public ProviderOptions Instagram { get; set; } = new();
}

public record ExternalIdentity(string Provider, string Key, string? Email, bool EmailVerified, string? FirstName, string? LastName, string? Username, string? AvatarUrl);

public record OAuthState(string Provider, string Mode, Guid? UserId, string ReturnTo, string Nonce);

public record PendingSignup(string Provider, string Key, string? Username, string? Name, string? AvatarUrl);

public class ExternalAuthException(string message) : Exception(message);

public static class Providers
{
    public const string Google = "google", Apple = "apple", Instagram = "instagram";
    public static readonly string[] All = [Google, Apple, Instagram];
    public static string Display(string p) => p switch { Google => "Google", Apple => "Apple", Instagram => "Instagram", _ => p };
}

public class ExternalAuthService(
    IOptions<ExternalAuthOptions> opts, IDataProtectionProvider dp, IHttpClientFactory http, AppDbContext db, AuthService auth, IEmailSender email, ILogger<ExternalAuthService> log)
{
    private readonly ExternalAuthOptions _o = opts.Value;
    private readonly ITimeLimitedDataProtector _state = dp.CreateProtector("oauth-state").ToTimeLimitedDataProtector();
    private readonly ITimeLimitedDataProtector _pending = dp.CreateProtector("oauth-pending").ToTimeLimitedDataProtector();
    private static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web);

    private static readonly ConfigurationManager<OpenIdConnectConfiguration> GoogleOidc =
        new("https://accounts.google.com/.well-known/openid-configuration", new OpenIdConnectConfigurationRetriever());
    private static readonly ConfigurationManager<OpenIdConnectConfiguration> AppleOidc =
        new("https://appleid.apple.com/.well-known/openid-configuration", new OpenIdConnectConfigurationRetriever());

    public string BaseUrl => _o.PublicBaseUrl.TrimEnd('/');

    public ProviderOptions Config(string provider) => provider switch
    {
        Providers.Google => _o.Google,
        Providers.Apple => _o.Apple,
        Providers.Instagram => _o.Instagram,
        _ => throw new ExternalAuthException("Unknown sign-in provider"),
    };

    public bool IsConfigured(string provider)
    {
        var c = Config(provider);
        return provider == Providers.Apple
            ? !string.IsNullOrWhiteSpace(c.ClientId) && !string.IsNullOrWhiteSpace(c.TeamId) && !string.IsNullOrWhiteSpace(c.KeyId) && !string.IsNullOrWhiteSpace(c.PrivateKey)
            : !string.IsNullOrWhiteSpace(c.ClientId) && !string.IsNullOrWhiteSpace(c.ClientSecret);
    }

    public bool UsesDevStub(string provider) => !IsConfigured(provider) && _o.DevStub;
    public bool IsAvailable(string provider) => IsConfigured(provider) || _o.DevStub;

    public string RedirectUri(string provider) => $"{BaseUrl}/api/auth/oauth/{provider}/callback";

    // ---------- state ----------
    public string ProtectState(OAuthState s) => _state.Protect(JsonSerializer.Serialize(s, Json), TimeSpan.FromMinutes(15));

    public OAuthState UnprotectState(string? state)
    {
        try { return JsonSerializer.Deserialize<OAuthState>(_state.Unprotect(state ?? ""), Json)!; }
        catch { throw new ExternalAuthException("Your sign-in session expired. Please try again."); }
    }

    public string ProtectPending(PendingSignup p) => _pending.Protect(JsonSerializer.Serialize(p, Json), TimeSpan.FromMinutes(30));

    public PendingSignup UnprotectPending(string token)
    {
        try { return JsonSerializer.Deserialize<PendingSignup>(_pending.Unprotect(token), Json)!; }
        catch { throw new ExternalAuthException("This sign-up link expired. Please start again."); }
    }

    public static string SafeReturnTo(string? returnTo) =>
        !string.IsNullOrEmpty(returnTo) && returnTo.StartsWith('/') && !returnTo.StartsWith("//") ? returnTo : "/app/campaigns";

    // ---------- authorize URLs ----------
    public string AuthorizeUrl(string provider, string state, string nonce)
    {
        if (UsesDevStub(provider)) return $"{BaseUrl}/auth/dev?provider={provider}&state={Uri.EscapeDataString(state)}";
        if (!IsConfigured(provider)) throw new ExternalAuthException($"{Providers.Display(provider)} sign-in is not configured");
        var c = Config(provider);
        var redirect = Uri.EscapeDataString(RedirectUri(provider));
        var s = Uri.EscapeDataString(state);
        return provider switch
        {
            Providers.Google => $"https://accounts.google.com/o/oauth2/v2/auth?client_id={Uri.EscapeDataString(c.ClientId!)}&redirect_uri={redirect}&response_type=code&scope={Uri.EscapeDataString("openid email profile")}&state={s}&nonce={nonce}&prompt=select_account",
            Providers.Apple => $"https://appleid.apple.com/auth/authorize?client_id={Uri.EscapeDataString(c.ClientId!)}&redirect_uri={redirect}&response_type=code&response_mode=form_post&scope={Uri.EscapeDataString("name email")}&state={s}&nonce={nonce}",
            Providers.Instagram when UsesUnifiedLogin(c) => $"https://www.facebook.com/dialog/oauth?client_id={Uri.EscapeDataString(c.ClientId!)}&config_id={Uri.EscapeDataString(c.ConfigId!)}&redirect_uri={redirect}&response_type=code&state={s}",
            Providers.Instagram => $"https://www.instagram.com/oauth/authorize?client_id={Uri.EscapeDataString(c.ClientId!)}&redirect_uri={redirect}&response_type=code&scope=instagram_business_basic&state={s}",
            _ => throw new ExternalAuthException("Unknown sign-in provider"),
        };
    }

    // ---------- code exchange ----------
    public async Task<ExternalIdentity> ExchangeAsync(string provider, string code, string nonce, string? appleUserJson, CancellationToken ct)
    {
        var c = Config(provider);
        var client = http.CreateClient();
        switch (provider)
        {
            case Providers.Google:
            {
                var res = await client.PostAsync("https://oauth2.googleapis.com/token", new FormUrlEncodedContent(new Dictionary<string, string>
                {
                    ["code"] = code, ["client_id"] = c.ClientId!, ["client_secret"] = c.ClientSecret!,
                    ["redirect_uri"] = RedirectUri(provider), ["grant_type"] = "authorization_code",
                }), ct);
                var tok = await ReadToken(res, ct);
                var jwt = await ValidateIdToken(tok.IdToken, GoogleOidc, ["https://accounts.google.com", "accounts.google.com"], c.ClientId!, nonce, ct);
                return new ExternalIdentity(provider, jwt.Subject, Claim(jwt, "email"), Claim(jwt, "email_verified") == "true",
                    Claim(jwt, "given_name"), Claim(jwt, "family_name"), null, Claim(jwt, "picture"));
            }
            case Providers.Apple:
            {
                var res = await client.PostAsync("https://appleid.apple.com/auth/token", new FormUrlEncodedContent(new Dictionary<string, string>
                {
                    ["code"] = code, ["client_id"] = c.ClientId!, ["client_secret"] = AppleClientSecret(c),
                    ["redirect_uri"] = RedirectUri(provider), ["grant_type"] = "authorization_code",
                }), ct);
                var tok = await ReadToken(res, ct);
                var jwt = await ValidateIdToken(tok.IdToken, AppleOidc, ["https://appleid.apple.com"], c.ClientId!, nonce, ct);
                string? first = null, last = null;
                // Apple only sends the user's name on the very first authorization, as a form field.
                if (!string.IsNullOrWhiteSpace(appleUserJson))
                {
                    try
                    {
                        using var doc = JsonDocument.Parse(appleUserJson);
                        if (doc.RootElement.TryGetProperty("name", out var n))
                        {
                            first = n.TryGetProperty("firstName", out var f) ? f.GetString() : null;
                            last = n.TryGetProperty("lastName", out var l) ? l.GetString() : null;
                        }
                    }
                    catch (JsonException) { }
                }
                var verified = Claim(jwt, "email_verified") is "true" or "True";
                return new ExternalIdentity(provider, jwt.Subject, Claim(jwt, "email"), verified, first, last, null, null);
            }
            case Providers.Instagram when UsesUnifiedLogin(c):
                return await ExchangeUnifiedAsync(client, c, code, ct);
            case Providers.Instagram:
            {
                var res = await client.PostAsync("https://api.instagram.com/oauth/access_token", new FormUrlEncodedContent(new Dictionary<string, string>
                {
                    ["client_id"] = c.ClientId!, ["client_secret"] = c.ClientSecret!, ["grant_type"] = "authorization_code",
                    ["redirect_uri"] = RedirectUri(provider), ["code"] = code,
                }), ct);
                var body = await res.Content.ReadAsStringAsync(ct);
                if (!res.IsSuccessStatusCode) throw new ExternalAuthException("Instagram rejected the sign-in. Please try again.");
                using var doc = JsonDocument.Parse(body);
                var root = doc.RootElement.TryGetProperty("data", out var d) && d.ValueKind == JsonValueKind.Array ? d[0] : doc.RootElement;
                var token = root.GetProperty("access_token").GetString()!;
                var me = await client.GetFromJsonAsync<InstagramMe>($"https://graph.instagram.com/v26.0/me?fields=user_id,username,name,profile_picture_url&access_token={Uri.EscapeDataString(token)}", ct)
                         ?? throw new ExternalAuthException("Couldn't read your Instagram profile");
                var key = me.UserId ?? me.Id ?? throw new ExternalAuthException("Couldn't read your Instagram profile");
                var (fn, ln) = SplitName(me.Name);
                return new ExternalIdentity(provider, key, null, false, fn, ln, me.Username, me.ProfilePictureUrl);
            }
        }
        throw new ExternalAuthException("Unknown sign-in provider");
    }

    private static bool UsesUnifiedLogin(ProviderOptions c) => !string.IsNullOrWhiteSpace(c.ConfigId);

    /// <summary>Meta Unified login: the token belongs to a system user, so the Instagram account is looked up from its assigned accounts.</summary>
    private async Task<ExternalIdentity> ExchangeUnifiedAsync(HttpClient client, ProviderOptions c, string code, CancellationToken ct)
    {
        using var tokenDoc = await ReadGraph(client, "/oauth/access_token" +
            $"?client_id={Uri.EscapeDataString(c.ClientId!)}&client_secret={Uri.EscapeDataString(c.ClientSecret!)}" +
            $"&redirect_uri={Uri.EscapeDataString(RedirectUri(Providers.Instagram))}&code={Uri.EscapeDataString(code)}", null, ct);
        var token = tokenDoc.RootElement.TryGetProperty("access_token", out var t) ? t.GetString() : null;
        if (string.IsNullOrEmpty(token)) throw new ExternalAuthException("Instagram rejected the sign-in. Please try again.");

        using var accounts = await ReadGraph(client, "/me/assigned_instagram_accounts?fields=id,username", token, ct);
        var list = accounts.RootElement.TryGetProperty("data", out var d) && d.ValueKind == JsonValueKind.Array ? d.EnumerateArray().ToList() : [];
        if (list.Count == 0) throw new ExternalAuthException("No Instagram professional account was shared. Choose a Business or Creator account and try again.");
        // Signing in as whichever account happens to come first could open the wrong profile.
        if (list.Count > 1) throw new ExternalAuthException("Choose only one Instagram account to sign in with");
        var id = list[0].GetProperty("id").GetString()!;
        var username = list[0].TryGetProperty("username", out var u) ? u.GetString() : null;

        // Name and photo only prefill the profile, so sign-in continues without them.
        string? name = null, avatar = null;
        try
        {
            using var profile = await ReadGraph(client, $"/{Uri.EscapeDataString(id)}?fields=name,profile_picture_url", token, ct);
            name = profile.RootElement.TryGetProperty("name", out var n) ? n.GetString() : null;
            avatar = profile.RootElement.TryGetProperty("profile_picture_url", out var p) ? p.GetString() : null;
        }
        catch (ExternalAuthException) { }
        var (first, last) = SplitName(name);
        return new ExternalIdentity(Providers.Instagram, id, null, false, first, last, username, avatar);
    }

    private async Task<JsonDocument> ReadGraph(HttpClient client, string path, string? token, CancellationToken ct)
    {
        using var req = new HttpRequestMessage(HttpMethod.Get, MetaGraph.BaseUrl + path);
        if (token != null) req.Headers.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
        using var res = await client.SendAsync(req, ct);
        var body = await res.Content.ReadAsStringAsync(ct);
        if (res.IsSuccessStatusCode) return JsonDocument.Parse(body);
        log.LogWarning("Meta request to {Path} failed with {Status}: {Error}", path.Split('?')[0], (int)res.StatusCode, MetaGraph.ErrorSummary(body));
        throw new ExternalAuthException("Instagram rejected the sign-in. Please try again.");
    }

    private record TokenResponse(string IdToken);
    private class InstagramMe
    {
        [JsonPropertyName("id")] public string? Id { get; set; }
        [JsonPropertyName("user_id")] public string? UserId { get; set; }
        [JsonPropertyName("username")] public string? Username { get; set; }
        [JsonPropertyName("name")] public string? Name { get; set; }
        [JsonPropertyName("profile_picture_url")] public string? ProfilePictureUrl { get; set; }
    }

    private static async Task<TokenResponse> ReadToken(HttpResponseMessage res, CancellationToken ct)
    {
        var body = await res.Content.ReadAsStringAsync(ct);
        if (!res.IsSuccessStatusCode) throw new ExternalAuthException("The provider rejected the sign-in. Please try again.");
        using var doc = JsonDocument.Parse(body);
        var idToken = doc.RootElement.TryGetProperty("id_token", out var t) ? t.GetString() : null;
        return new TokenResponse(idToken ?? throw new ExternalAuthException("The provider didn't return an identity token"));
    }

    private static async Task<JwtSecurityToken> ValidateIdToken(string idToken, ConfigurationManager<OpenIdConnectConfiguration> oidc, string[] issuers, string audience, string nonce, CancellationToken ct)
    {
        var cfg = await oidc.GetConfigurationAsync(ct);
        var handler = new JwtSecurityTokenHandler { MapInboundClaims = false };
        handler.ValidateToken(idToken, new TokenValidationParameters
        {
            ValidIssuers = issuers,
            ValidAudience = audience,
            IssuerSigningKeys = cfg.SigningKeys,
            ValidateLifetime = true,
        }, out var validated);
        var jwt = (JwtSecurityToken)validated;
        if (Claim(jwt, "nonce") != nonce) throw new ExternalAuthException("Sign-in could not be verified. Please try again.");
        return jwt;
    }

    private static string? Claim(JwtSecurityToken jwt, string type) => jwt.Claims.FirstOrDefault(c => c.Type == type)?.Value;

    private static string AppleClientSecret(ProviderOptions c)
    {
        using var key = ECDsa.Create();
        var pem = c.PrivateKey!.Contains("BEGIN") ? c.PrivateKey : $"-----BEGIN PRIVATE KEY-----\n{c.PrivateKey}\n-----END PRIVATE KEY-----";
        key.ImportFromPem(pem);
        var creds = new SigningCredentials(new ECDsaSecurityKey(key) { KeyId = c.KeyId }, SecurityAlgorithms.EcdsaSha256);
        var now = DateTime.UtcNow;
        var token = new JwtSecurityToken(c.TeamId, "https://appleid.apple.com",
            [new System.Security.Claims.Claim("sub", c.ClientId!)], now, now.AddMinutes(5), creds);
        return new JwtSecurityTokenHandler().WriteToken(token);
    }

    public static (string? First, string? Last) SplitName(string? name)
    {
        if (string.IsNullOrWhiteSpace(name)) return (null, null);
        var parts = name.Trim().Split(' ', 2, StringSplitOptions.RemoveEmptyEntries);
        return (parts[0], parts.Length > 1 ? parts[1] : null);
    }

    // ---------- account resolution ----------
    public abstract record Outcome;
    public record SignedIn(User User, bool IsNew) : Outcome;
    public record Linked(User User) : Outcome;
    public record NeedsEmail(string PendingToken, string? Username) : Outcome;

    public async Task<Outcome> CompleteAsync(OAuthState state, ExternalIdentity id, CancellationToken ct)
    {
        var existing = await db.UserLogins.FirstOrDefaultAsync(l => l.Provider == id.Provider && l.ProviderKey == id.Key, ct);
        var name = Providers.Display(id.Provider);

        if (state.Mode == "link")
        {
            var user = await db.Users.Include(u => u.Logins).FirstOrDefaultAsync(u => u.Id == state.UserId, ct)
                       ?? throw new ExternalAuthException("Please log in again to connect accounts");
            if (existing != null && existing.UserId != user.Id)
                throw new ExternalAuthException($"This {name} account is already connected to another WeCollab account");
            if (existing == null)
            {
                if (user.Logins.Any(l => l.Provider == id.Provider))
                    throw new ExternalAuthException($"A different {name} account is already connected. Disconnect it first.");
                db.UserLogins.Add(new UserLogin { UserId = user.Id, Provider = id.Provider, ProviderKey = id.Key, Email = id.Email, Username = id.Username });
                await db.SaveChangesAsync(ct);
            }
            return new Linked(user);
        }

        if (existing != null)
        {
            var user = await db.Users.FirstAsync(u => u.Id == existing.UserId, ct);
            return new SignedIn(user, false);
        }

        var mail = id.Email?.Trim().ToLowerInvariant();
        if (!string.IsNullOrEmpty(mail))
        {
            var byEmail = await db.Users.FirstOrDefaultAsync(u => u.Email == mail, ct);
            if (byEmail != null)
            {
                // Only auto-link when the provider vouches for the email; otherwise someone could claim another user's account.
                if (!id.EmailVerified) throw new ExternalAuthException($"An account with {mail} already exists. Log in with your password and connect {name} in Settings.");
                // An unverified account may have been registered by someone else with this address; don't hand it over.
                if (!byEmail.EmailVerified) throw new ExternalAuthException($"An account with {mail} is waiting for email verification. Log in with your password and verify it, or reset the password, then connect {name} in Settings.");
                db.UserLogins.Add(new UserLogin { UserId = byEmail.Id, Provider = id.Provider, ProviderKey = id.Key, Email = mail, Username = id.Username });
                byEmail.EmailVerified = true;
                if (string.IsNullOrEmpty(byEmail.AvatarUrl)) byEmail.AvatarUrl = id.AvatarUrl;
                await db.SaveChangesAsync(ct);
                return new SignedIn(byEmail, false);
            }
            var created = await CreateUserAsync(mail, id.EmailVerified, id, ct);
            return new SignedIn(created, true);
        }

        // Instagram doesn't share an email address, so ask for one before creating the account.
        var name2 = string.Join(' ', new[] { id.FirstName, id.LastName }.Where(s => !string.IsNullOrWhiteSpace(s)));
        return new NeedsEmail(ProtectPending(new PendingSignup(id.Provider, id.Key, id.Username, name2, id.AvatarUrl)), id.Username);
    }

    public async Task<(User User, string? DevCode)> CompletePendingAsync(string pendingToken, string emailAddress, CancellationToken ct)
    {
        var p = UnprotectPending(pendingToken);
        var mail = emailAddress.Trim().ToLowerInvariant();
        if (!mail.Contains('@')) throw new ExternalAuthException("Enter a valid email address");
        if (await db.UserLogins.AnyAsync(l => l.Provider == p.Provider && l.ProviderKey == p.Key, ct))
            throw new ExternalAuthException($"This {Providers.Display(p.Provider)} account is already registered. Log in instead.");
        if (await db.Users.AnyAsync(u => u.Email == mail, ct))
            throw new ExternalAuthException($"An account with {mail} already exists. Log in and connect {Providers.Display(p.Provider)} in Settings.");
        var (first, last) = SplitName(p.Name);
        var user = await CreateUserAsync(mail, false, new ExternalIdentity(p.Provider, p.Key, mail, false, first, last, p.Username, p.AvatarUrl), ct);
        user.VerificationCode = AuthService.NewCode();
        user.VerificationCodeExpiresAt = DateTime.UtcNow.AddMinutes(30);
        await db.SaveChangesAsync(ct);
        await email.SendAsync(mail, "Verify your email", $"Your WeCollab code is {user.VerificationCode}");
        return (user, user.VerificationCode);
    }

    private async Task<User> CreateUserAsync(string mail, bool verified, ExternalIdentity id, CancellationToken ct)
    {
        var user = new User
        {
            Email = mail, EmailVerified = verified, FirstName = id.FirstName ?? "", LastName = id.LastName ?? "", AvatarUrl = id.AvatarUrl,
        };
        db.Users.Add(user);
        db.UserLogins.Add(new UserLogin { UserId = user.Id, Provider = id.Provider, ProviderKey = id.Key, Email = id.Email, Username = id.Username });
        if (id.Provider == Providers.Instagram && id.Username != null)
        {
            var biz = new Business { OwnerId = user.Id, Name = "", Instagram = id.Username };
            db.Businesses.Add(biz);
            db.NotificationSettings.Add(new NotificationSettings { BusinessId = biz.Id, PreferencesJson = Controllers.NotificationDefaults.Json });
        }
        await db.SaveChangesAsync(ct);
        return user;
    }

    public string Token(User u) => auth.CreateToken(u);
}
