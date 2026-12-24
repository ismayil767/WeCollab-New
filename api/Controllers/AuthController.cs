using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.EntityFrameworkCore;
using WeCollab.Api.Data;
using WeCollab.Api.Domain;
using WeCollab.Api.Services;

namespace WeCollab.Api.Controllers;

public record RegisterRequest(string Email, string Password, string? FirstName, string? LastName);
public record LoginRequest(string Email, string Password);
public record CodeRequest(string Code);
public record EmailRequest(string Email);
public record ResetVerifyRequest(string Email, string Code);
public record ResetRequest(string Email, string Code, string Password);

[Route("api/auth")]
public class AuthController(AppDbContext db, AuthService auth, IEmailSender email, IWebHostEnvironment env, ILogger<AuthController> log, CodeAttempts attempts) : AppController(db)
{
    private const string TooMany = "Too many wrong codes. Request a new code and try again.";

    /// <summary>Sends and reports whether it worked, so a mail outage can't block sign up or leak which emails exist.</summary>
    private async Task<bool> TrySendAsync(string to, string subject, string body)
    {
        try { await email.SendAsync(to, subject, body); return true; }
        catch (Exception ex) { log.LogError(ex, "Could not email {To}: {Subject}", to, subject); return false; }
    }

    private async Task<object> Session(User u) => new { token = auth.CreateToken(u), user = await UserResultAsync(u) };

    public static object UserDto(User u, IEnumerable<object> logins) => new
    {
        u.Id, u.Email, u.FirstName, u.LastName, u.Phone, u.AvatarUrl, u.Language,
        u.EmailVerified, u.ReceiveCreatorOffers,
        hasPassword = !string.IsNullOrEmpty(u.PasswordHash),
        logins,
        role = u.Role.ToString(),
        u.UpdatedAt,
    };

    private object DevCode(string? code) => env.IsDevelopment() ? new { devCode = code } : new { };

    [AllowAnonymous, HttpPost("register"), EnableRateLimiting("auth")]
    public async Task<IActionResult> Register(RegisterRequest req)
    {
        var mail = req.Email.Trim().ToLowerInvariant();
        if (!mail.Contains('@')) return BadRequest(new { message = "Enter a valid email address" });
        if (req.Password.Length < 8) return BadRequest(new { message = "Password must be at least 8 characters" });
        if (await Db.Users.AnyAsync(u => u.Email == mail)) return Conflict(new { message = "An account with this email already exists" });

        var user = new User { Email = mail, FirstName = req.FirstName?.Trim() ?? "", LastName = req.LastName?.Trim() ?? "" };
        user.PasswordHash = auth.Hash(user, req.Password);
        user.VerificationCode = AuthService.NewCode();
        user.VerificationCodeExpiresAt = DateTime.UtcNow.AddMinutes(30);
        Db.Users.Add(user);
        await Db.SaveChangesAsync();
        var sent = await TrySendAsync(mail, "Verify your email", $"Your WeCollab code is {user.VerificationCode}");
        return Ok(new { session = await Session(user), emailSent = sent, dev = DevCode(user.VerificationCode) });
    }

    [AllowAnonymous, HttpPost("login"), EnableRateLimiting("auth")]
    public async Task<IActionResult> Login(LoginRequest req)
    {
        var mail = req.Email.Trim().ToLowerInvariant();
        var user = await Db.Users.FirstOrDefaultAsync(u => u.Email == mail);
        if (user != null && string.IsNullOrEmpty(user.PasswordHash))
        {
            var ps = await Db.UserLogins.Where(l => l.UserId == user.Id).Select(l => l.Provider).ToListAsync();
            if (ps.Count > 0) return Unauthorized(new { message = $"This account signs in with {string.Join(" or ", ps.Select(Providers.Display))}. Use the button above." });
        }
        if (user == null || !auth.Verify(user, req.Password))
            return Unauthorized(new { message = "Incorrect email or password" });
        return Ok(await Session(user));
    }

    [HttpGet("me")]
    public async Task<IActionResult> Me()
    {
        var user = await Db.Users.FindAsync(UserId);
        return user == null ? Unauthorized() : Ok(await UserResultAsync(user));
    }

    [HttpPost("verify"), EnableRateLimiting("auth")]
    public async Task<IActionResult> Verify(CodeRequest req)
    {
        var user = await Db.Users.FindAsync(UserId);
        if (user == null) return Unauthorized();
        if (user.VerificationCode == null || user.VerificationCode != req.Code || user.VerificationCodeExpiresAt < DateTime.UtcNow)
        {
            if (user.VerificationCode != null && attempts.Fail("verify", user.Id.ToString()))
            {
                user.VerificationCode = null;
                await Db.SaveChangesAsync();
                return BadRequest(new { message = TooMany });
            }
            return BadRequest(new { message = "That code is incorrect or expired" });
        }
        attempts.Reset("verify", user.Id.ToString());
        user.EmailVerified = true;
        user.VerificationCode = null;
        await Db.SaveChangesAsync();
        return Ok(await UserResultAsync(user));
    }

    [HttpPost("resend"), EnableRateLimiting("auth")]
    public async Task<IActionResult> Resend()
    {
        var user = await Db.Users.FindAsync(UserId);
        if (user == null) return Unauthorized();
        user.VerificationCode = AuthService.NewCode();
        user.VerificationCodeExpiresAt = DateTime.UtcNow.AddMinutes(30);
        attempts.Reset("verify", user.Id.ToString());
        await Db.SaveChangesAsync();
        if (!await TrySendAsync(user.Email, "Verify your email", $"Your WeCollab code is {user.VerificationCode}"))
            return StatusCode(502, new { message = "We couldn't send the email just now. Try again in a moment." });
        return Ok(DevCode(user.VerificationCode));
    }

    [AllowAnonymous, HttpPost("forgot"), EnableRateLimiting("auth")]
    public async Task<IActionResult> Forgot(EmailRequest req)
    {
        var mail = req.Email.Trim().ToLowerInvariant();
        var user = await Db.Users.FirstOrDefaultAsync(u => u.Email == mail);
        if (user == null) return Ok(new { }); // don't leak which emails exist
        user.ResetCode = AuthService.NewCode();
        user.ResetCodeExpiresAt = DateTime.UtcNow.AddMinutes(30);
        attempts.Reset("reset", user.Id.ToString());
        await Db.SaveChangesAsync();
        await TrySendAsync(mail, "Reset your password", $"Your WeCollab reset code is {user.ResetCode}");
        return Ok(DevCode(user.ResetCode));
    }

    [AllowAnonymous, HttpPost("forgot/verify"), EnableRateLimiting("auth")]
    public async Task<IActionResult> ForgotVerify(ResetVerifyRequest req)
    {
        var (user, error) = await CheckResetCodeAsync(req.Email, req.Code);
        return user == null ? error! : Ok(new { });
    }

    [AllowAnonymous, HttpPost("reset"), EnableRateLimiting("auth")]
    public async Task<IActionResult> Reset(ResetRequest req)
    {
        if (req.Password.Length < 8) return BadRequest(new { message = "Password must be at least 8 characters" });
        var (user, error) = await CheckResetCodeAsync(req.Email, req.Code);
        if (user == null) return error!;
        user.PasswordHash = auth.Hash(user, req.Password);
        user.ResetCode = null;
        attempts.Reset("reset", user.Id.ToString());
        user.EmailVerified = true;
        await Db.SaveChangesAsync();
        return Ok(await Session(user));
    }

    /// <summary>Checks a password reset code, discarding it after too many wrong guesses.</summary>
    private async Task<(User? User, IActionResult? Error)> CheckResetCodeAsync(string email, string code)
    {
        var invalid = BadRequest(new { message = "That code is incorrect or expired" });
        var user = await Db.Users.FirstOrDefaultAsync(u => u.Email == email.Trim().ToLowerInvariant());
        if (user?.ResetCode == null || user.ResetCodeExpiresAt < DateTime.UtcNow) return (null, invalid);
        if (user.ResetCode == code) return (user, null);
        if (attempts.Fail("reset", user.Id.ToString()))
        {
            user.ResetCode = null;
            await Db.SaveChangesAsync();
            return (null, BadRequest(new { message = TooMany }));
        }
        return (null, invalid);
    }
}
