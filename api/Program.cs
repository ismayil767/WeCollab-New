using System.Text;
using System.Text.Json.Serialization;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using WeCollab.Api.Data;
using WeCollab.Api.Services;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddDbContext<AppDbContext>(o => o.UseNpgsql(builder.Configuration.GetConnectionString("Default")));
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
if (jwt.Key.Length < 32) throw new InvalidOperationException("Jwt:Key must be configured (min 32 chars).");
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
    var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
    await db.Database.MigrateAsync();
    if (app.Configuration.GetValue("Seed", true))
        await Seeder.SeedAsync(db, scope.ServiceProvider.GetRequiredService<AuthService>());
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
