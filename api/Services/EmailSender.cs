using System.Net;
using System.Net.Http.Json;
using System.Net.Mail;
using Microsoft.Extensions.Options;

namespace WeCollab.Api.Services;

public interface IEmailSender
{
    /// <summary>Delivers the message. Throws when delivery fails, so callers can decide whether that is fatal.</summary>
    Task SendAsync(string to, string subject, string body);
}

/// <summary>Email delivery settings, bound from the "Email" configuration section.</summary>
public class EmailOptions
{
    /// <summary>Sender shown to the recipient, e.g. "WeCollab &lt;hello@wecollab.az&gt;".</summary>
    public string From { get; set; } = "WeCollab <onboarding@resend.dev>";
    /// <summary>Resend API key (re_...). Takes precedence over SMTP when set.</summary>
    public string? ResendApiKey { get; set; }
    public SmtpOptions Smtp { get; set; } = new();
}

public class SmtpOptions
{
    public string? Host { get; set; }
    public int Port { get; set; } = 587;
    public string? User { get; set; }
    public string? Password { get; set; }
    /// <summary>STARTTLS (true, the usual choice for port 587). Port 465 is implicit TLS and is detected automatically.</summary>
    public bool UseSsl { get; set; } = true;
}

/// <summary>Development sender: writes emails to the log instead of delivering them.</summary>
public class LogEmailSender(ILogger<LogEmailSender> log) : IEmailSender
{
    public Task SendAsync(string to, string subject, string body)
    {
        log.LogInformation("EMAIL to {To}: {Subject} \u2014 {Body}", to, subject, body);
        return Task.CompletedTask;
    }
}

/// <summary>Sends through Resend's HTTP API (https://resend.com/docs/api-reference/emails/send-email).</summary>
public class ResendEmailSender(IHttpClientFactory http, IOptions<EmailOptions> options, ILogger<ResendEmailSender> log) : IEmailSender
{
    public async Task SendAsync(string to, string subject, string body)
    {
        var o = options.Value;
        var client = http.CreateClient();
        client.Timeout = TimeSpan.FromSeconds(15);
        using var req = new HttpRequestMessage(HttpMethod.Post, "https://api.resend.com/emails");
        req.Headers.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", o.ResendApiKey);
        req.Content = JsonContent.Create(new { from = o.From, to = new[] { to }, subject, text = body });
        using var res = await client.SendAsync(req);
        if (!res.IsSuccessStatusCode)
        {
            var detail = await res.Content.ReadAsStringAsync();
            log.LogError("Resend rejected the email to {To}: {Status} {Detail}", to, (int)res.StatusCode, detail);
            throw new InvalidOperationException($"Email delivery failed ({(int)res.StatusCode}).");
        }
        log.LogInformation("Sent \"{Subject}\" to {To} via Resend", subject, to);
    }
}

/// <summary>Sends over SMTP (Gmail, Zoho, Brevo, Mailgun, ...).</summary>
public class SmtpEmailSender(IOptions<EmailOptions> options, ILogger<SmtpEmailSender> log) : IEmailSender
{
    public async Task SendAsync(string to, string subject, string body)
    {
        var o = options.Value;
        var s = o.Smtp;
        using var client = new SmtpClient(s.Host, s.Port)
        {
            // Port 465 expects TLS from the first byte, which SmtpClient cannot do; 587 (STARTTLS) is the portable choice.
            EnableSsl = s.UseSsl || s.Port == 465,
            Credentials = string.IsNullOrWhiteSpace(s.User) ? null : new NetworkCredential(s.User, s.Password),
            Timeout = 15000,
        };
        var from = MailAddress.TryCreate(o.From, out var parsed) ? parsed : new MailAddress(s.User ?? "no-reply@wecollab.az", "WeCollab");
        using var mail = new MailMessage(from, new MailAddress(to)) { Subject = subject, Body = body };
        try
        {
            await client.SendMailAsync(mail);
            log.LogInformation("Sent \"{Subject}\" to {To} via {Host}", subject, to, s.Host);
        }
        catch (Exception ex)
        {
            log.LogError(ex, "SMTP delivery to {To} via {Host}:{Port} failed", to, s.Host, s.Port);
            throw new InvalidOperationException("Email delivery failed.", ex);
        }
    }
}
