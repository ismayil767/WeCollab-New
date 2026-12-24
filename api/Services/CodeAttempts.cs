using Microsoft.Extensions.Caching.Memory;

namespace WeCollab.Api.Services;

/// <summary>
/// Counts wrong guesses of a 6-digit code. After <see cref="Max"/> misses the caller throws the code away,
/// so it can't be brute forced within its 30 minutes.
/// </summary>
public class CodeAttempts(IMemoryCache cache)
{
    public const int Max = 5;

    private static string Key(string purpose, string who) => $"code-attempts:{purpose}:{who}";

    /// <summary>Records a miss and returns true when the code should now be discarded.</summary>
    public bool Fail(string purpose, string who)
    {
        var key = Key(purpose, who);
        var n = cache.GetOrCreate(key, e => { e.AbsoluteExpirationRelativeToNow = TimeSpan.FromMinutes(30); return 0; }) + 1;
        cache.Set(key, n, TimeSpan.FromMinutes(30));
        return n >= Max;
    }

    public void Reset(string purpose, string who) => cache.Remove(Key(purpose, who));
}
