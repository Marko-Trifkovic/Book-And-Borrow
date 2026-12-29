using BookBorrow.Services;

namespace BookBorrow.WebAPI;

public class ReservationExpiryService(IServiceScopeFactory scopeFactory, ILogger<ReservationExpiryService> logger) : BackgroundService
{
    private static readonly TimeSpan Interval = TimeSpan.FromMinutes(5);

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        using PeriodicTimer timer = new PeriodicTimer(Interval);
        do
        {
            try
            {
                using IServiceScope scope = scopeFactory.CreateScope();
                int expired = await scope.ServiceProvider.GetRequiredService<IReservationService>().ExpireOverdueAsync();
                if (expired > 0)
                    logger.LogInformation("Isteklo rezervacija: {Count}", expired);
            }
            catch (Exception exception)
            {
                logger.LogError(exception, "Provjera isteklih rezervacija nije uspjela.");
            }
        }
        while (await timer.WaitForNextTickAsync(stoppingToken));
    }
}
