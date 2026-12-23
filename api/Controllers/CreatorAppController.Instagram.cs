using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using WeCollab.Api.Domain;
using WeCollab.Api.Services;

namespace WeCollab.Api.Controllers;

public record CreatorInstagramRequest(string Ticket, string Verifier);
public record CreatorInstagramCompleteRequest(string Pending, string Email);

/// <summary>
/// Instagram sign-in for the creator app. The app opens the URL from <c>auth/instagram/url</c> in a browser tab, gets a sealed
/// ticket back on its deep link, and trades it here for a session. New accounts get a creator profile, not a business.
/// </summary>
public partial class CreatorAppController
{
    [AllowAnonymous, HttpGet("auth/instagram/url")]
    public IActionResult InstagramUrl([FromQuery] string? challenge, [FromServices] ExternalAuthService ext)
    {
        try { return Ok(new { url = ext.MobileStartUrl(Providers.Instagram, challenge ?? "") }); }
        catch (ExternalAuthException e) { return BadRequest(new { message = e.Message }); }
    }

    [AllowAnonymous, HttpPost("auth/instagram")]
    public async Task<IActionResult> InstagramSignIn(CreatorInstagramRequest req, [FromServices] ExternalAuthService ext, CancellationToken ct)
    {
        ExternalIdentity id;
        try { id = ext.RedeemMobileTicket(req.Ticket, req.Verifier); }
        catch (ExternalAuthException e) { return BadRequest(new { message = e.Message }); }

        var login = await Db.UserLogins.FirstOrDefaultAsync(l => l.Provider == id.Provider && l.ProviderKey == id.Key, ct);
        if (login == null)
        {
            // Instagram doesn't share an email address, so the app asks for one before the account is created.
            var name = string.Join(' ', new[] { id.FirstName, id.LastName }.Where(s => !string.IsNullOrWhiteSpace(s)));
            return Ok(new { pending = ext.ProtectPending(new PendingSignup(id.Provider, id.Key, id.Username, name, id.AvatarUrl)), username = id.Username });
        }
        var user = await Db.Users.FirstAsync(u => u.Id == login.UserId, ct);
        var creator = await Db.Creators.FirstOrDefaultAsync(c => c.UserId == user.Id, ct);
        if (creator == null)
            return Unauthorized(new { message = "This Instagram account belongs to a business account. Use the WeCollab website instead." });
        return Ok(new { token = auth.CreateToken(user), creator = await ProfileAsync(creator, user) });
    }

    [AllowAnonymous, HttpPost("auth/instagram/complete")]
    public async Task<IActionResult> InstagramComplete(CreatorInstagramCompleteRequest req, [FromServices] ExternalAuthService ext, CancellationToken ct)
    {
        PendingSignup p;
        string mail;
        try
        {
            // The app has no way to connect Instagram to an existing account yet, so don't point there.
            (p, mail) = await ext.ValidatePendingAsync(req.Pending, req.Email ?? "", ct, "Log in with your password instead.");
        }
        catch (ExternalAuthException e) { return BadRequest(new { message = e.Message }); }

        var (first, last) = ExternalAuthService.SplitName(p.Name);
        var name = string.IsNullOrWhiteSpace(p.Name) ? p.Username ?? "" : p.Name;
        var user = new User { Email = mail, FirstName = first ?? "", LastName = last ?? "", AvatarUrl = p.AvatarUrl, Role = UserRole.Creator };
        var creator = new Creator
        {
            UserId = user.Id, Name = name, Handle = await UniqueHandleAsync(p.Username ?? name), Instagram = p.Username,
            Verified = false, ReviewStatus = "Pending", Categories = "", AgeJson = "[]", LocationJson = "[]",
        };
        Db.Users.Add(user);
        Db.UserLogins.Add(new UserLogin { UserId = user.Id, Provider = p.Provider, ProviderKey = p.Key, Email = mail, Username = p.Username });
        Db.Creators.Add(creator);
        await Db.SaveChangesAsync(ct);
        // The app's onboarding starts by requesting the email code, so none is sent here.
        return Ok(new { token = auth.CreateToken(user), creator = await ProfileAsync(creator, user) });
    }
}
