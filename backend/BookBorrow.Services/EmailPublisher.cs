using BookBorrow.Model.Messages;
using EasyNetQ;
using Microsoft.Extensions.Logging;

namespace BookBorrow.Services;

public interface IEmailPublisher
{
    Task PublishAsync(EmailMessage message);
}

public class EmailPublisher(IBus bus, ILogger<EmailPublisher> logger) : IEmailPublisher
{
    public async Task PublishAsync(EmailMessage message)
    {
        try
        {
            await bus.PubSub.PublishAsync(message);
        }
        catch (Exception exception)
        {
            logger.LogError(exception, "Slanje e-mail poruke za {To} u RabbitMQ nije uspjelo.", message.To);
        }
    }
}
