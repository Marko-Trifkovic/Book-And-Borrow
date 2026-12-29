using System.Net;
using System.Net.Mail;
using BookBorrow.Model.Messages;
using EasyNetQ;

namespace BookBorrow.Worker;

public class EmailConsumer(IBus bus, IConfiguration configuration, ILogger<EmailConsumer> logger) : BackgroundService
{
    private const int MaxRetries = 4;

    private readonly string _host = configuration["Smtp:Host"] ?? throw new InvalidOperationException("Smtp__Host nije postavljen u .env");
    private readonly int _port = int.Parse(configuration["Smtp:Port"] ?? "2525");
    private readonly NetworkCredential _credentials = new(configuration["Smtp:Username"], configuration["Smtp:Password"]);
    private readonly bool _enableSsl = bool.Parse(configuration["Smtp:EnableSsl"] ?? "true");
    private readonly string _from = configuration["Smtp:From"] ?? "noreply@bookborrow.ba";

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        await bus.PubSub.SubscribeAsync<EmailMessage>("bookborrow-email", SendAsync, stoppingToken);
        logger.LogInformation("Worker čeka e-mail poruke.");
    }

    private async Task SendAsync(EmailMessage message)
    {
        using SmtpClient client = new SmtpClient(_host, _port) { Credentials = _credentials, EnableSsl = _enableSsl };
        using MailMessage mail = new MailMessage(_from, message.To, message.Subject, message.Body);
        for (int attempt = 0; ; attempt++)
        {
            try
            {
                await client.SendMailAsync(mail);
                break;
            }
            catch (SmtpException exception) when (attempt < MaxRetries)
            {
                TimeSpan delay = TimeSpan.FromSeconds(Math.Pow(2, attempt));
                logger.LogWarning(exception, "Slanje na {To} nije uspjelo, novi pokušaj za {Delay} s.", message.To, delay.TotalSeconds);
                await Task.Delay(delay);
            }
        }
        logger.LogInformation("Poslan e-mail \"{Subject}\" na {To}", message.Subject, message.To);
    }
}
