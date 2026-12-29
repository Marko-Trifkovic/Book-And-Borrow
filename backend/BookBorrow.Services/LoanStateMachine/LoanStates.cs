using System.Security.Cryptography;
using BookBorrow.Model.Enums;
using BookBorrow.Model.Exceptions;
using BookBorrow.Model.Messages;
using BookBorrow.Services.Database;
using Microsoft.EntityFrameworkCore;

namespace BookBorrow.Services.LoanStateMachine;

public abstract class BaseLoanState(BookBorrowDbContext database, IReservationService reservationService)
{
    protected BookBorrowDbContext Database { get; } = database;
    protected IReservationService ReservationService { get; } = reservationService;

    public abstract LoanStatus Status { get; }

    public virtual List<string> AllowedActions => [];

    public virtual Task<List<EmailMessage>> ApproveAsync(Loan loan, int adminUserId) => throw NotAllowed("odobriti");

    public virtual Task<List<EmailMessage>> RejectAsync(Loan loan, int adminUserId, string reason) => throw NotAllowed("odbiti");

    public virtual Task<List<EmailMessage>> PickupAsync(Loan loan, int adminUserId) => throw NotAllowed("označiti kao preuzetu");

    public virtual Task<List<EmailMessage>> ReturnAsync(Loan loan, int adminUserId) => throw NotAllowed("označiti kao vraćenu");

    public virtual Task<List<EmailMessage>> CancelAsync(Loan loan, int userId) => throw NotAllowed("otkazati");

    protected void ChangeStatus(Loan loan, LoanStatus toStatus, int userId, string? reason = null)
    {
        Database.LoanStatusHistory.Add(new LoanStatusHistory
        {
            LoanId = loan.Id,
            FromStatus = loan.Status,
            ToStatus = toStatus,
            ChangedByUserId = userId,
            ChangedAt = DateTime.UtcNow,
            Reason = reason,
        });
        loan.Status = toStatus;
    }

    private BusinessException NotAllowed(string action) => new($"Posudbu u trenutnom statusu nije moguće {action}.");
}

public class PendingLoanState(BookBorrowDbContext database, IReservationService reservationService)
    : BaseLoanState(database, reservationService)
{
    public override LoanStatus Status => LoanStatus.Pending;

    public override List<string> AllowedActions => ["Approve", "Reject", "Cancel"];

    public override async Task<List<EmailMessage>> ApproveAsync(Loan loan, int adminUserId)
    {
        Reservation? reservation = await Database.Reservations.FirstOrDefaultAsync(reservation =>
            reservation.UserId == loan.UserId && reservation.BookId == loan.BookId && reservation.Status == ReservationStatus.Notified);
        if (reservation != null)
        {
            reservation.Status = ReservationStatus.Fulfilled;
            loan.BookCopyId = reservation.BookCopyId;
        }
        else
        {
            BookCopy copy = await Database.BookCopies
                .Where(copy => copy.BookId == loan.BookId && copy.Status == BookCopyStatus.Available)
                .OrderByDescending(copy => copy.Id == loan.BookCopyId)
                .ThenBy(copy => copy.Id)
                .FirstOrDefaultAsync()
                ?? throw new BusinessException("Nema slobodnih primjeraka ove knjige, pa zahtjev nije moguće odobriti.");
            copy.Status = BookCopyStatus.Reserved;
            loan.BookCopyId = copy.Id;
        }

        loan.ApprovedAt = DateTime.UtcNow;
        loan.PickupCode = NewPickupCode();
        ChangeStatus(loan, LoanStatus.Approved, adminUserId);

        return [Database.AddNotification(loan.User, "Zahtjev odobren", $"Knjiga \"{loan.Book.Title}\" vas čeka u biblioteci. Kod za preuzimanje: {loan.PickupCode}.")];
    }

    public static string NewPickupCode() => RandomNumberGenerator.GetString("ABCDEFGHJKLMNPQRSTUVWXYZ23456789", 8);

    public override Task<List<EmailMessage>> RejectAsync(Loan loan, int adminUserId, string reason)
    {
        loan.RejectionReason = reason;
        ChangeStatus(loan, LoanStatus.Rejected, adminUserId, reason);

        return Task.FromResult<List<EmailMessage>>([Database.AddNotification(loan.User, "Zahtjev odbijen", $"Zahtjev za knjigu \"{loan.Book.Title}\" je odbijen: {reason}")]);
    }

    public override Task<List<EmailMessage>> CancelAsync(Loan loan, int userId)
    {
        ChangeStatus(loan, LoanStatus.Cancelled, userId);

        return Task.FromResult<List<EmailMessage>>([]);
    }
}

public class ApprovedLoanState(BookBorrowDbContext database, IReservationService reservationService)
    : BaseLoanState(database, reservationService)
{
    public override LoanStatus Status => LoanStatus.Approved;

    public override List<string> AllowedActions => ["Pickup", "Cancel"];

    public override async Task<List<EmailMessage>> PickupAsync(Loan loan, int adminUserId)
    {
        decimal unpaidFines = await Database.GetUnpaidFinesAsync(loan.UserId);
        if (unpaidFines > 0)
            throw new BusinessException($"Član ima neplaćenu kaznu od {unpaidFines:0.00} KM. Naplatite je prije preuzimanja.");

        loan.BookCopy!.Status = BookCopyStatus.Borrowed;
        loan.BorrowedAt = DateTime.UtcNow;
        loan.DueDate = loan.BorrowedAt.Value.AddDays(14);
        ChangeStatus(loan, LoanStatus.Borrowed, adminUserId);

        return [Database.AddNotification(loan.User, "Knjiga preuzeta", $"Posudili ste knjigu \"{loan.Book.Title}\". Rok za povrat je {loan.DueDate:dd.MM.yyyy}.")];
    }

    public override async Task<List<EmailMessage>> CancelAsync(Loan loan, int userId)
    {
        ChangeStatus(loan, LoanStatus.Cancelled, userId);
        List<EmailMessage> emails = [Database.AddNotification(loan.User, "Posudba otkazana", $"Odobrena posudba knjige \"{loan.Book.Title}\" je otkazana.")];
        EmailMessage? nextInQueueEmail = await ReservationService.ReleaseCopyAsync(loan.BookCopy!);
        if (nextInQueueEmail != null)
            emails.Add(nextInQueueEmail);

        return emails;
    }
}

public class BorrowedLoanState(BookBorrowDbContext database, IReservationService reservationService, FineSettings fineSettings)
    : BaseLoanState(database, reservationService)
{
    public override LoanStatus Status => LoanStatus.Borrowed;

    public override List<string> AllowedActions => ["Return"];

    public override async Task<List<EmailMessage>> ReturnAsync(Loan loan, int adminUserId)
    {
        loan.ReturnedAt = DateTime.UtcNow;
        ChangeStatus(loan, LoanStatus.Completed, adminUserId);
        loan.Fine = FineService.CreateForReturn(loan, fineSettings.DailyAmount);
        List<EmailMessage> emails = [];
        EmailMessage? nextInQueueEmail = await ReservationService.ReleaseCopyAsync(loan.BookCopy!);
        if (nextInQueueEmail != null)
            emails.Add(nextInQueueEmail);

        return emails;
    }
}

public class ClosedLoanState(LoanStatus status, BookBorrowDbContext database, IReservationService reservationService)
    : BaseLoanState(database, reservationService)
{
    public override LoanStatus Status => status;
}
