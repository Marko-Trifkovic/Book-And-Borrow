using BookBorrow.Model.Enums;
using BookBorrow.Model.Exceptions;
using BookBorrow.Model.Messages;
using BookBorrow.Model.Requests;
using BookBorrow.Model.Responses;
using BookBorrow.Model.SearchObjects;
using BookBorrow.Services.Database;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Storage;

namespace BookBorrow.Services;

public class ReservationService(BookBorrowDbContext database, IMapper mapper, IEmailPublisher emailPublisher)
    : BaseService<ReservationResponse, ReservationSearchObject, Reservation>(database, mapper), IReservationService
{
    public static readonly TimeSpan PickupWindow = TimeSpan.FromHours(48);

    protected override IQueryable<Reservation> AddIncludes(IQueryable<Reservation> query) => query
        .Include(reservation => reservation.User)
        .Include(reservation => reservation.Book)
        .Include(reservation => reservation.BookCopy);

    protected override IQueryable<Reservation> ApplyFilter(IQueryable<Reservation> query, ReservationSearchObject search)
    {
        if (search.UserId != null)
            query = query.Where(reservation => reservation.UserId == search.UserId);
        if (search.BookId != null)
            query = query.Where(reservation => reservation.BookId == search.BookId);
        if (search.Status != null)
            query = query.Where(reservation => reservation.Status == search.Status);

        return query;
    }

    protected override ReservationResponse MapToResponse(Reservation reservation)
    {
        ReservationResponse response = base.MapToResponse(reservation);
        response.UserFullName = $"{reservation.User.FirstName} {reservation.User.LastName}";
        response.InventoryCode = reservation.BookCopy?.InventoryCode;

        return response;
    }

    public async Task<ReservationResponse> CreateAsync(int userId, ReservationInsertRequest request)
    {
        await using IDbContextTransaction transaction = await Database.Database.BeginTransactionAsync();
        await Database.LockBookAsync(request.BookId);

        Book book = await Database.Books.FindAsync(request.BookId) ?? throw new NotFoundException("Knjiga ne postoji.");
        if (await Database.BookCopies.AnyAsync(copy => copy.BookId == book.Id && copy.Status == BookCopyStatus.Available))
            throw new BusinessException($"Knjiga \"{book.Title}\" ima slobodnih primjeraka. Pošaljite zahtjev za posudbu.");
        if (await Database.Reservations.AnyAsync(reservation => reservation.UserId == userId && reservation.BookId == book.Id
            && (reservation.Status == ReservationStatus.Waiting || reservation.Status == ReservationStatus.Notified)))
            throw new BusinessException($"Već imate aktivnu rezervaciju za knjigu \"{book.Title}\".");
        if (await Database.Loans.AnyAsync(loan => loan.UserId == userId && loan.BookId == book.Id
            && (loan.Status == LoanStatus.Pending || loan.Status == LoanStatus.Approved || loan.Status == LoanStatus.Borrowed)))
            throw new BusinessException($"Već imate otvoren zahtjev ili posudbu za knjigu \"{book.Title}\".");

        User user = await Database.Users.FirstAsync(user => user.Id == userId);
        Reservation reservation = new Reservation { UserId = userId, BookId = book.Id, Status = ReservationStatus.Waiting, CreatedAt = DateTime.UtcNow };
        Database.Reservations.Add(reservation);
        EmailMessage email = Database.AddNotification(user, "Rezervacija zaprimljena", $"Nalazite se u redu čekanja za knjigu \"{book.Title}\".");
        await Database.SaveChangesAsync();
        await transaction.CommitAsync();

        await emailPublisher.PublishAsync(email);

        return await GetByIdAsync(reservation.Id);
    }

    public async Task<ReservationResponse> CancelAsync(int userId, bool isAdmin, int reservationId)
    {
        await using IDbContextTransaction transaction = await Database.Database.BeginTransactionAsync();
        Reservation? reservation = await LoadAndLockAsync(reservationId);
        if (reservation == null || (!isAdmin && reservation.UserId != userId))
            throw new NotFoundException("Rezervacija ne postoji.");
        if (reservation.Status is not (ReservationStatus.Waiting or ReservationStatus.Notified))
            throw new BusinessException($"Rezervaciju u statusu {reservation.Status} nije moguće otkazati.");

        BookCopy? releasedCopy = reservation.Status == ReservationStatus.Notified ? reservation.BookCopy : null;
        reservation.Status = ReservationStatus.Cancelled;
        EmailMessage? nextInQueueEmail = releasedCopy != null ? await ReleaseCopyAsync(releasedCopy) : null;
        await Database.SaveChangesAsync();
        await transaction.CommitAsync();

        if (nextInQueueEmail != null)
            await emailPublisher.PublishAsync(nextInQueueEmail);

        return await GetByIdAsync(reservationId);
    }

    public async Task<int> ExpireOverdueAsync()
    {
        List<int> overdueIds = await Database.Reservations
            .Where(reservation => reservation.Status == ReservationStatus.Notified && reservation.ExpiresAt < DateTime.UtcNow)
            .Select(reservation => reservation.Id)
            .ToListAsync();

        int expiredCount = 0;
        foreach (int reservationId in overdueIds)
        {
            await using IDbContextTransaction transaction = await Database.Database.BeginTransactionAsync();
            Reservation reservation = (await LoadAndLockAsync(reservationId))!;
            bool hasPendingLoan = await Database.Loans.AnyAsync(loan =>
                loan.UserId == reservation.UserId && loan.BookId == reservation.BookId && loan.Status == LoanStatus.Pending);
            if (reservation.Status != ReservationStatus.Notified || hasPendingLoan)
                continue;

            reservation.Status = ReservationStatus.Expired;
            EmailMessage expiredEmail = Database.AddNotification(reservation.User, "Rezervacija istekla",
                $"Rok za preuzimanje knjige \"{reservation.Book.Title}\" je istekao i primjerak je proslijeđen dalje.");
            EmailMessage? nextInQueueEmail = await ReleaseCopyAsync(reservation.BookCopy!);
            await Database.SaveChangesAsync();
            await transaction.CommitAsync();

            await emailPublisher.PublishAsync(expiredEmail);
            if (nextInQueueEmail != null)
                await emailPublisher.PublishAsync(nextInQueueEmail);
            expiredCount++;
        }

        return expiredCount;
    }

    public async Task<EmailMessage?> ReleaseCopyAsync(BookCopy copy)
    {
        Reservation? nextReservation = await Database.Reservations
            .Include(reservation => reservation.User)
            .Include(reservation => reservation.Book)
            .Where(reservation => reservation.BookId == copy.BookId && reservation.Status == ReservationStatus.Waiting)
            .OrderBy(reservation => reservation.CreatedAt)
            .FirstOrDefaultAsync();
        if (nextReservation == null)
        {
            copy.Status = BookCopyStatus.Available;

            return null;
        }

        copy.Status = BookCopyStatus.Reserved;
        nextReservation.Status = ReservationStatus.Notified;
        nextReservation.BookCopyId = copy.Id;
        nextReservation.NotifiedAt = DateTime.UtcNow;
        nextReservation.ExpiresAt = nextReservation.NotifiedAt.Value.Add(PickupWindow);

        return Database.AddNotification(nextReservation.User, "Rezervisana knjiga je dostupna",
            $"Knjiga \"{nextReservation.Book.Title}\" je dostupna. Pošaljite zahtjev za posudbu do {nextReservation.ExpiresAt:dd.MM.yyyy HH:mm} (UTC).");
    }

    private async Task<Reservation?> LoadAndLockAsync(int reservationId)
    {
        int bookId = await Database.Reservations.Where(reservation => reservation.Id == reservationId).Select(reservation => reservation.BookId).FirstOrDefaultAsync();
        await Database.LockBookAsync(bookId);

        return await Database.Reservations
            .Include(reservation => reservation.User)
            .Include(reservation => reservation.Book)
            .Include(reservation => reservation.BookCopy)
            .FirstOrDefaultAsync(reservation => reservation.Id == reservationId);
    }
}
