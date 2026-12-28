using System.Text;
using System.Text.Json.Serialization;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using WeCollab.Api.Data;
using WeCollab.Api.Services;

var builder = WebApplication.CreateBuilder(args);
var cfg = builder.Configuration;

// Accept the usual hosting conventions: a postgres:// URI under common names, or an Npgsql/URI string in ConnectionStrings__Default.
static string? ToNpgsql(string? raw, string? schema)
{
    raw = raw?.Trim().Trim('"', '\'').Trim();
    if (string.IsNullOrEmpty(raw)) return null;
    if (!raw.StartsWith("postgres", StringComparison.OrdinalIgnoreCase)) return raw;
    if (!Uri.TryCreate(raw, UriKind.Absolute, out var u)) return null;
    var userInfo = u.UserInfo.Split(':', 2);
    var query = System.Web.HttpUtility.ParseQueryString(u.Query);
    return new Npgsql.NpgsqlConnectionStringBuilder
    {
        Host = u.Host,
        Port = u.Port > 0 ? u.Port : 5432,
        Database = u.AbsolutePath.TrimStart('/') is { Length: > 0 } name ? name : "postgres",
        Username = Uri.UnescapeDataString(userInfo[0]),
        Password = userInfo.Length > 1 ? Uri.UnescapeDataString(userInfo[1]) : null,
        SslMode = u.Host is "localhost" or "127.0.0.1" || query["sslmode"] == "disable" ? Npgsql.SslMode.Prefer : Npgsql.SslMode.Require,
        SearchPath = string.IsNullOrWhiteSpace(schema) ? null : schema,
    }.ConnectionString;
}

string? connectionString = null;
foreach (var key in new[] { "DATABASE_URL", "POSTGRES_URL", "SUPABASE_DB_URL", "ConnectionStrings:Default", "ConnectionStrings:DefaultConnection" })
{
    var value = cfg[key];
    if (string.IsNullOrWhiteSpace(value)) continue;
    connectionString = ToNpgsql(value, cfg["DATABASE_SCHEMA"]);
    Console.WriteLine(connectionString is null
        ? $"fail: {key} is set but is not a valid postgres URI or connection string."
        : $"info: Using database from {key}.");
    if (connectionString is not null) break;
}
cfg["ConnectionStrings:Default"] = connectionString;
if (string.IsNullOrWhiteSpace(connectionString))
    Console.WriteLine("fail: No database configured. Set DATABASE_URL (postgresql://user:pass@host:port/db) or ConnectionStrings__Default.");

// Without an explicit Jwt:Key, derive a stable secret from the (secret) connection string so tokens survive restarts.
if ((cfg["Jwt:Key"] ?? "").Length < 32)
{
    cfg["Jwt:Key"] = string.IsNullOrWhiteSpace(connectionString)
        ? Convert.ToHexString(System.Security.Cryptography.RandomNumberGenerator.GetBytes(32))
        : Convert.ToHexString(System.Security.Cryptography.SHA256.HashData(Encoding.UTF8.GetBytes("wecollab-jwt:" + connectionString)));
    Console.WriteLine("warn: Jwt:Key not configured; using a generated key.");
}

builder.Services.AddDbContext<AppDbContext>(o => o.UseNpgsql(connectionString));
builder.Services.Configure<JwtOptions>(builder.Configuration.GetSection("Jwt"));
builder.Services.AddSingleton<AuthService>();
// Email: Resend when an API key is set, otherwise SMTP, otherwise log-only (development).
builder.Services.Configure<EmailOptions>(builder.Configuration.GetSection("Email"));
var emailOptions = builder.Configuration.GetSection("Email").Get<EmailOptions>() ?? new EmailOptions();
string emailSenderName;
if (!string.IsNullOrWhiteSpace(emailOptions.ResendApiKey))
{
    builder.Services.AddSingleton<IEmailSender, ResendEmailSender>();
    emailSenderName = "resend";
    Console.WriteLine($"info: Email via Resend, from {emailOptions.From}.");
}
else if (!string.IsNullOrWhiteSpace(emailOptions.Smtp.Host))
{
    builder.Services.AddSingleton<IEmailSender, SmtpEmailSender>();
    emailSenderName = "smtp";
    Console.WriteLine($"info: Email via SMTP {emailOptions.Smtp.Host}:{emailOptions.Smtp.Port}, from {emailOptions.From}.");
}
else
{
    builder.Services.AddSingleton<IEmailSender, LogEmailSender>();
    emailSenderName = "log";
    Console.WriteLine("warn: No email provider configured; verification and reset codes are only written to the log. Set Email__ResendApiKey or Email__Smtp__Host.");
}
builder.Services.Configure<ExternalAuthOptions>(o =>
{
    builder.Configuration.GetSection("Auth").Bind(o);
    if (builder.Configuration["Auth:DevStub"] == null) o.DevStub = builder.Environment.IsDevelopment();
});
builder.Services.AddScoped<ExternalAuthService>();
builder.Services.Configure<InstagramInsightsOptions>(builder.Configuration.GetSection("InstagramInsights"));
builder.Services.AddScoped<InstagramInsightsService>();
builder.Services.AddHttpClient();
builder.Services.AddDataProtection();
builder.Services.AddMemoryCache();
builder.Services.AddSingleton<CodeAttempts>();

// Render sits behind Vercel's proxy: trust X-Forwarded-* so HTTPS, client IPs and secure cookies are right.
builder.Services.Configure<Microsoft.AspNetCore.Builder.ForwardedHeadersOptions>(o =>
{
    o.ForwardedHeaders = Microsoft.AspNetCore.HttpOverrides.ForwardedHeaders.XForwardedFor | Microsoft.AspNetCore.HttpOverrides.ForwardedHeaders.XForwardedProto;
    o.ForwardLimit = 2;
    o.KnownNetworks.Clear();
    o.KnownProxies.Clear();
});

// Slow down guessing of passwords and 6-digit codes: 20 tries a minute per client on the sign-in endpoints.
builder.Services.AddRateLimiter(o =>
{
    o.RejectionStatusCode = StatusCodes.Status429TooManyRequests;
    o.OnRejected = async (ctx, ct) =>
        await ctx.HttpContext.Response.WriteAsJsonAsync(new { message = "Too many attempts. Wait a minute and try again." }, ct);
    o.AddPolicy("auth", ctx => System.Threading.RateLimiting.RateLimitPartition.GetFixedWindowLimiter(
        ctx.Connection.RemoteIpAddress?.ToString() ?? "unknown",
        _ => new System.Threading.RateLimiting.FixedWindowRateLimiterOptions { PermitLimit = 20, Window = TimeSpan.FromMinutes(1) }));
});

var jwt = builder.Configuration.GetSection("Jwt").Get<JwtOptions>()!;
builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(o =>
    {
        o.MapInboundClaims = false;
        o.TokenValidationParameters = new TokenValidationParameters
        {
            ValidIssuer = jwt.Issuer,
            ValidAudience = jwt.Audience,
            IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwt.Key)),
        };
    });
builder.Services.AddAuthorization();
builder.Services.AddControllers().AddJsonOptions(o => o.JsonSerializerOptions.Converters.Add(new JsonStringEnumConverter()));
builder.Services.AddOpenApi();
builder.Services.AddCors(o => o.AddDefaultPolicy(p => p
    .WithOrigins(builder.Configuration.GetSection("Cors:Origins").Get<string[]>() ?? ["http://localhost:5173"])
    .AllowAnyHeader().AllowAnyMethod()));

var app = builder.Build();

using (var scope = app.Services.CreateScope())
{
    try
    {
        var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
        await db.Database.MigrateAsync();
        if (app.Configuration.GetValue("Seed", true))
            await Seeder.SeedAsync(db, scope.ServiceProvider.GetRequiredService<AuthService>());
    }
    catch (Exception ex)
    {
        // Keep the process up (health checks, static assets) and surface the cause in the logs instead of crash-looping.
        app.Logger.LogError(ex, "Database migration/seed failed. Check ConnectionStrings__Default or DATABASE_URL.");
    }
}

if (app.Environment.IsDevelopment()) app.MapOpenApi();

app.UseForwardedHeaders();
app.UseExceptionHandler(e => e.Run(async ctx =>
{
    var ex = ctx.Features.Get<Microsoft.AspNetCore.Diagnostics.IExceptionHandlerFeature>()?.Error;
    var known = ex is BadHttpRequestException or UnauthorizedAccessException;
    ctx.Response.StatusCode = ex is BadHttpRequestException ? 400 : ex is UnauthorizedAccessException ? 401 : 500;
    await ctx.Response.WriteAsJsonAsync(new { message = known ? ex!.Message : "Something went wrong" });
}));
app.UseCors();
app.UseRateLimiter();
var uploadsDir = Path.Combine(app.Environment.ContentRootPath, "wwwroot", "uploads");
Directory.CreateDirectory(uploadsDir);
app.UseStaticFiles(new StaticFileOptions
{
    FileProvider = new Microsoft.Extensions.FileProviders.PhysicalFileProvider(uploadsDir),
    RequestPath = "/uploads",
});
app.UseAuthentication();
app.UseAuthorization();
app.MapControllers();
app.MapGet("/", () => Results.Ok(new { service = "WeCollab API", health = "/api/health" }));
app.MapGet("/api/health", async (AppDbContext db) =>
{
    bool database;
    try { database = !string.IsNullOrWhiteSpace(connectionString) && await db.Database.CanConnectAsync(); }
    catch { database = false; }
    var body = new { ok = database, database, email = emailSenderName };
    return database ? Results.Ok(body) : Results.Json(body, statusCode: StatusCodes.Status503ServiceUnavailable);
});
app.MapGet("/health/live", () => Results.Ok(new { ok = true }));

app.Run();
