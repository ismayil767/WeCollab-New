using System.Net.Http.Headers;
using System.Text.Json;
using System.Text.RegularExpressions;
using Microsoft.Extensions.Options;

namespace WeCollab.Api.Services;

public class InstagramInsightsOptions
{
    /// <summary>Id of WeCollab's own Instagram professional account, which the lookups run as.</summary>
    public string? AccountId { get; set; }
    /// <summary>Access token for that account (instagram_basic, instagram_manage_insights, pages_read_engagement).</summary>
    public string? AccessToken { get; set; }
}

/// <param name="EngagementRate">Average (likes + comments) per recent post, as a percentage of followers. Null when it can't be calculated.</param>
/// <param name="AvgViews">Average views across the recent posts that report them.</param>
public record InstagramStats(string Username, int Followers, int MediaCount, double? EngagementRate, int? AvgViews, int PostsSampled);

public class InstagramInsightsException(string message) : Exception(message);

/// <summary>Reads public stats of Business and Creator accounts through Meta's Business Discovery API.</summary>
public partial class InstagramInsightsService(IOptions<InstagramInsightsOptions> opts, IHttpClientFactory http, ILogger<InstagramInsightsService> log)
{
    private const int SampleSize = 25;
    private readonly InstagramInsightsOptions _o = opts.Value;

    public bool IsConfigured => !string.IsNullOrWhiteSpace(_o.AccountId) && !string.IsNullOrWhiteSpace(_o.AccessToken);

    // The username is embedded in the field expression, so only accept Instagram's own character set.
    [GeneratedRegex(@"^[A-Za-z0-9._]{1,30}\z")]
    private static partial Regex UsernamePattern();

    public async Task<InstagramStats> GetAsync(string username, CancellationToken ct)
    {
        if (!IsConfigured) throw new InstagramInsightsException("Instagram insights are not configured");
        username = username.Trim().TrimStart('@');
        if (!UsernamePattern().IsMatch(username)) throw new InstagramInsightsException("That isn't a valid Instagram username");

        var fields = $"business_discovery.username({username}){{followers_count,media_count,media.limit({SampleSize}){{like_count,comments_count,view_count}}}}";
        using var req = new HttpRequestMessage(HttpMethod.Get, $"{MetaGraph.BaseUrl}/{Uri.EscapeDataString(_o.AccountId!)}?fields={Uri.EscapeDataString(fields)}");
        req.Headers.Authorization = new AuthenticationHeaderValue("Bearer", _o.AccessToken);
        using var res = await http.CreateClient().SendAsync(req, ct);
        var body = await res.Content.ReadAsStringAsync(ct);
        if (!res.IsSuccessStatusCode)
        {
            log.LogWarning("Business Discovery failed with {Status}: {Error}", (int)res.StatusCode, MetaGraph.ErrorSummary(body));
            throw new InstagramInsightsException("Couldn't read that Instagram account. It must be a public Business or Creator account.");
        }
        using var doc = JsonDocument.Parse(body);
        if (!doc.RootElement.TryGetProperty("business_discovery", out var profile))
            throw new InstagramInsightsException("Instagram returned no data for that account");
        return Parse(username, profile);
    }

    public static InstagramStats Parse(string username, JsonElement profile)
    {
        var followers = Number(profile, "followers_count") ?? 0;
        var posts = profile.TryGetProperty("media", out var m) && m.TryGetProperty("data", out var d) && d.ValueKind == JsonValueKind.Array ? d.EnumerateArray().ToList() : [];
        // Creators can hide like counts; leave those posts out instead of counting them as zero.
        var rated = posts.Where(p => Number(p, "like_count") != null).ToList();
        var views = posts.Select(p => Number(p, "view_count")).OfType<int>().ToList();
        double? rate = followers > 0 && rated.Count > 0
            ? Math.Round(rated.Average(p => (double)Number(p, "like_count")!.Value + (Number(p, "comments_count") ?? 0)) / followers * 100, 2)
            : null;
        return new InstagramStats(username, followers, Number(profile, "media_count") ?? 0, rate,
            views.Count > 0 ? (int)Math.Round(views.Average()) : null, rated.Count);
    }

    private static int? Number(JsonElement e, string key) =>
        e.TryGetProperty(key, out var v) && v.ValueKind == JsonValueKind.Number && v.TryGetInt64(out var n) ? (int)Math.Min(n, int.MaxValue) : null;
}

public static class MetaGraph
{
    public const string BaseUrl = "https://graph.facebook.com/v27.0";

    /// <summary>The code and message of a Graph API error, without the rest of the response.</summary>
    public static string ErrorSummary(string body)
    {
        try
        {
            using var doc = JsonDocument.Parse(body);
            var e = doc.RootElement.GetProperty("error");
            return $"{(e.TryGetProperty("code", out var c) ? c.ToString() : "?")} {(e.TryGetProperty("message", out var m) ? m.GetString() : "")}";
        }
        catch (Exception ex) when (ex is JsonException or KeyNotFoundException or InvalidOperationException) { return "unreadable response"; }
    }
}
