namespace WeCollab.Api.Services;

public interface IEmailSender
{
    Task SendAsync(string to, string subject, string body);
}

/// <summary>Development sender: writes emails to the log instead of delivering them.</summary>
public class LogEmailSender(ILogger<LogEmailSender> log) : IEmailSender
{
    public Task SendAsync(string to, string subject, string body)
    {
        log.LogInformation("EMAIL to {To}: {Subject} — {Body}", to, subject, body);
        return Task.CompletedTask;
    }
}
