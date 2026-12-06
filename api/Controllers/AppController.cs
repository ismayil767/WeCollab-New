using System.Text.Json;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using WeCollab.Api.Data;
using WeCollab.Api.Domain;
using WeCollab.Api.Services;

namespace WeCollab.Api.Controllers;

[ApiController]
[Authorize]
public abstract class AppController(AppDbContext db) : ControllerBase
{
    protected readonly AppDbContext Db = db;
    protected static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web);

    protected Guid UserId => User.UserId();

    protected async Task<Business> CurrentBusinessAsync()
    {
        var biz = await Db.Businesses.FirstOrDefaultAsync(b => b.OwnerId == UserId);
        if (biz != null) return biz;
        var user = await Db.Users.FindAsync(UserId) ?? throw new UnauthorizedAccessException();
        biz = new Business { OwnerId = user.Id, Name = "" };
        Db.Businesses.Add(biz);
        Db.NotificationSettings.Add(new NotificationSettings { BusinessId = biz.Id, PreferencesJson = NotificationDefaults.Json });
        await Db.SaveChangesAsync();
        return biz;
    }

    protected static T? FromJson<T>(string? json) =>
        string.IsNullOrWhiteSpace(json) ? default : JsonSerializer.Deserialize<T>(json, Json);

    protected static string ToJson<T>(T value) => JsonSerializer.Serialize(value, Json);

    protected static JsonElement ParseJson(string? json) =>
        JsonDocument.Parse(string.IsNullOrWhiteSpace(json) ? "{}" : json).RootElement.Clone();

    /// <summary>User payload including linked sign-in providers.</summary>
    protected async Task<object> UserResultAsync(User u)
    {
        var logins = await Db.UserLogins.Where(l => l.UserId == u.Id).Select(l => new { l.Provider, l.Email, l.Username }).ToListAsync();
        return AuthController.UserDto(u, logins);
    }
}

public static class NotificationDefaults
{
    public static readonly string Json = JsonSerializer.Serialize(new Dictionary<string, bool>
    {
        ["newApplications"] = true,
        ["newOffers"] = true,
        ["newMessages"] = false,
        ["dealReminders"] = true,
        ["productUpdates"] = false,
    });
}
