using System.Text;
using System.Text.Json.Serialization;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using WeCollab.Api.Data;
using WeCollab.Api.Services;

var builder = WebApplication.CreateBuilder(args);
var cfg = builder.Configuration;

// Hosting platforms usually expose a postgres:// URI (DATABASE_URL); translate it to an Npgsql connection string.
var databaseUrl = cfg["DATABASE_URL"];
if (!string.IsNullOrWhiteSpace(databaseUrl) && Uri.TryCreate(databaseUrl, UriKind.Absolute, out var dbUri) && dbUri.Scheme.StartsWith("postgres"))
{
    var userInfo = dbUri.UserInfo.Split(':', 2);
    cfg["ConnectionStrings:Default"] = new Npgsql.NpgsqlConnectionStringBuilder
    {
        Host = dbUri.Host,
        Port = dbUri.Port > 0 ? dbUri.Port : 5432,
        Database = dbUri.AbsolutePath.TrimStart('/') is { Length: > 0 } name ? name : "postgres",
        Username = Uri.UnescapeDataString(userInfo[0]),
        Password = userInfo.Length > 1 ? Uri.UnescapeDataString(userInfo[1]) : null,
        SslMode = dbUri.Host is "localhost" or "127.0.0.1" ? Npgsql.SslMode.Prefer : Npgsql.SslMode.Require,
        SearchPath = cfg["DATABASE_SCHEMA"],
    }.ConnectionString;
}
var connectionString = cfg.GetConnectionString("Default");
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
builder.Services.AddSingleton<IEmailSender, LogEmailSender>();
builder.Services.Configure<ExternalAuthOptions>(o =>
{
    builder.Configuration.GetSection("Auth").Bind(o);
    if (builder.Configuration["Auth:DevStub"] == null) o.DevStub = builder.Environment.IsDevelopment();
});
builder.Services.AddScoped<ExternalAuthService>();
builder.Services.AddHttpClient();
builder.Services.AddDataProtection();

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

app.UseExceptionHandler(e => e.Run(async ctx =>
{
    var ex = ctx.Features.Get<Microsoft.AspNetCore.Diagnostics.IExceptionHandlerFeature>()?.Error;
    var known = ex is BadHttpRequestException or UnauthorizedAccessException;
    ctx.Response.StatusCode = ex is BadHttpRequestException ? 400 : ex is UnauthorizedAccessException ? 401 : 500;
    await ctx.Response.WriteAsJsonAsync(new { message = known ? ex!.Message : "Something went wrong" });
}));
app.UseCors();
app.UseStaticFiles();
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
app.MapGet("/api/health", () => Results.Ok(new { ok = true }));
app.MapGet("/health/live", () => Results.Ok(new { ok = true }));

app.Run();
