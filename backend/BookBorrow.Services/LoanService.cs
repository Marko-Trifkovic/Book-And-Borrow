using BookBorrow.Model.Enums;
using BookBorrow.Model.Exceptions;
using BookBorrow.Model.Messages;
using BookBorrow.Model.Requests;
using BookBorrow.Model.Responses;
using BookBorrow.Model.SearchObjects;
using BookBorrow.Services.Database;
using BookBorrow.Services.LoanStateMachine;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Storage;

namespace BookBorrow.Services;

public class LoanService(BookBorrowDbContext database, IMapper mapper, IReservationService reservationService, IEmailPublisher emailPublisher, FineSettings fineSettings)
    : BaseService<LoanResponse, LoanSearchObject, Loan>(database, mapper), ILoanService
{
    private static readonly LoanStatus[] OpenStatuses = [LoanStatus.Pending, LoanStatus.Approved, LoanStatus.Borrowed];

    protected override IQueryable<Loan> AddIncludes(IQueryable<Loan> query) => query
        .Include(loan => loan.User)
        .Include(loan => loan.Book)
        .Include(loan => loan.BookCopy)
        .Include(loan => loan.Fine);

    protected override IQueryable<Loan> ApplyFilter(IQueryable<Loan> query, LoanSearchObject search)
    {
        if (!string.IsNullOrWhiteSpace(search.FTS))
        {
            query = query.Where(loan => loan.Book.Title.Contains(search.FTS)
                || (loan.User.FirstName + " " + loan.User.LastName).Contains(search.FTS));
        }
        if (search.UserId != null)
            query = query.Where(loan => loan.UserId == search.UserId);
        if (search.BookId != null)
            query = query.Where(loan => loan.BookId == search.BookId);
        if (search.Status != null)
            query = query.Where(loan => loan.Status == search.Status);
        if (search.Statuses is { Count: > 0 })
            query = query.Where(loan => search.Statuses.Contains(loan.Status));
        if (search.IsClosed != null)
            query = query.Where(loan => !OpenStatuses.Contains(loan.Status) == search.IsClosed);
        if (search.RequestedFrom != null)
            query = query.Where(loan => loan.RequestedAt >= search.RequestedFrom);
        if (search.RequestedTo != null)
            query = query.Where(loan => loan.RequestedAt <= search.RequestedTo);
        if (search.DueFrom != null)
            query = query.Where(loan => loan.DueDate >= search.DueFrom);
        if (search.DueTo != null)
            query = query.Where(loan => loan.DueDate <= search.DueTo);

        return query;
    }

    protected override LoanResponse MapToResponse(Loan loan)
    {
        LoanResponse response = base.MapToResponse(loan);
        response.UserFullName = $"{loan.User.FirstName} {loan.User.LastName}";
        response.InventoryCode = loan.BookCopy?.InventoryCode;
        response.IsOverdue = loan.Status == LoanStatus.Borrowed && loan.DueDate < DateTime.UtcNow;
        response.FineAmount = loan.Fine?.Amount;
        response.PickupCode = loan.Status == LoanStatus.Approved ? loan.PickupCode : null;
        response.AllowedActions = GetState(loan.Status).AllowedActions;

        return response;
    }

    public async Task<LoanResponse> CreateAsync(int userId, LoanInsertRequest request)
    {
        await using IDbContextTransaction transaction = await Database.Database.BeginTransactionAsync();
        await Database.LockBookAsync(request.BookId);

        Book book = await Database.Books.FindAsync(request.BookId) ?? throw new NotFoundException("Knjiga ne postoji.");
        decimal unpaidFines = await Database.GetUnpaidFinesAsync(userId);
        if (unpaidFines > 0)
            throw new BusinessException($"Imate neplaćenu kaznu od {unpaidFines:0.00} KM. Platite je na pultu biblioteke, pa pošaljite zahtjev.");
        if (await Database.Loans.AnyAsync(loan => loan.UserId == userId && loan.BookId == book.Id && OpenStatuses.Contains(loan.Status)))
            throw new BusinessException($"Već imate otvoren zahtjev ili posudbu za knjigu \"{book.Title}\".");

        bool hasAvailableCopy = await Database.BookCopies.AnyAsync(copy => copy.BookId == book.Id && copy.Status == BookCopyStatus.Available);
        bool hasReadyReservation = await Database.Reservations.AnyAsync(reservation =>
            reservation.UserId == userId && reservation.BookId == book.Id && reservation.Status == ReservationStatus.Notified);
        if (!hasAvailableCopy && !hasReadyReservation)
            throw new BusinessException($"Knjiga \"{book.Title}\" trenutno nema slobodnih primjeraka. Možete je rezervisati.");
        if (request.BookCopyId != null && !await Database.BookCopies.AnyAsync(copy =>
            copy.Id == request.BookCopyId && copy.BookId == book.Id && copy.Status == BookCopyStatus.Available))
            throw new BusinessException("Odabrani primjerak više nije slobodan. Odaberite drugi.");

        Loan newLoan = new Loan { UserId = userId, BookId = book.Id, BookCopyId = request.BookCopyId, Status = LoanStatus.Pending, RequestedAt = DateTime.UtcNow };
        newLoan.StatusHistory.Add(new LoanStatusHistory { ToStatus = LoanStatus.Pending, ChangedByUserId = userId, ChangedAt = newLoan.RequestedAt });
        Database.Loans.Add(newLoan);
        await Database.SaveChangesAsync();
        await transaction.CommitAsync();

        return await GetByIdAsync(newLoan.Id);
    }

    public Task<LoanResponse> ApproveAsync(int adminUserId, int loanId) =>
        TransitionAsync(loanId, adminUserId, true, (state, loan) => state.ApproveAsync(loan, adminUserId));

    public Task<LoanResponse> RejectAsync(int adminUserId, int loanId, string reason) =>
        TransitionAsync(loanId, adminUserId, true, (state, loan) => state.RejectAsync(loan, adminUserId, reason));

    public Task<LoanResponse> PickupAsync(int adminUserId, int loanId) =>
        TransitionAsync(loanId, adminUserId, true, (state, loan) => state.PickupAsync(loan, adminUserId));

    public async Task<LoanResponse> PickupByCodeAsync(int adminUserId, string code)
    {
        string normalizedCode = code.ToUpperInvariant();
        int loanId = await Database.Loans
            .Where(loan => loan.Status == LoanStatus.Approved && loan.PickupCode == normalizedCode)
            .Select(loan => loan.Id)
            .FirstOrDefaultAsync();
        if (loanId == 0)
            throw new NotFoundException($"Nema odobrene posudbe sa kodom {normalizedCode}. Provjerite kod ili je knjiga već preuzeta.");

        return await PickupAsync(adminUserId, loanId);
    }

    public Task<LoanResponse> ReturnAsync(int adminUserId, int loanId) =>
        TransitionAsync(loanId, adminUserId, true, (state, loan) => state.ReturnAsync(loan, adminUserId));

    public Task<LoanResponse> CancelAsync(int userId, bool isAdmin, int loanId) =>
        TransitionAsync(loanId, userId, isAdmin, (state, loan) => state.CancelAsync(loan, userId));

    public async Task<List<LoanStatusHistoryResponse>> GetHistoryAsync(int loanId)
    {
        if (!await Database.Loans.AnyAsync(loan => loan.Id == loanId))
            throw new NotFoundException("Posudba ne postoji.");

        return await Database.LoanStatusHistory
            .Where(history => history.LoanId == loanId)
            .OrderBy(history => history.ChangedAt)
            .Select(history => new LoanStatusHistoryResponse
            {
                FromStatus = history.FromStatus,
                ToStatus = history.ToStatus,
                ChangedByUserId = history.ChangedByUserId,
                ChangedByName = history.ChangedByUser.FirstName + " " + history.ChangedByUser.LastName,
                ChangedAt = history.ChangedAt,
                Reason = history.Reason,
            })
            .ToListAsync();
    }

    private async Task<LoanResponse> TransitionAsync(int loanId, int userId, bool isAdmin, Func<BaseLoanState, Loan, Task<List<EmailMessage>>> action)
    {
        await using IDbContextTransaction transaction = await Database.Database.BeginTransactionAsync();
        int bookId = await Database.Loans.Where(loan => loan.Id == loanId).Select(loan => loan.BookId).FirstOrDefaultAsync();
        await Database.LockBookAsync(bookId);

        Loan? loan = await Database.Loans
            .Include(loan => loan.User)
            .Include(loan => loan.Book)
            .Include(loan => loan.BookCopy)
            .FirstOrDefaultAsync(loan => loan.Id == loanId);
        if (loan == null || (!isAdmin && loan.UserId != userId))
            throw new NotFoundException("Posudba ne postoji.");
        if (!isAdmin && loan.Status != LoanStatus.Pending)
            throw new BusinessException("Član može otkazati samo zahtjev koji još nije odobren.");

        List<EmailMessage> emails = await action(GetState(loan.Status), loan);
        await Database.SaveChangesAsync();
        await transaction.CommitAsync();

        foreach (EmailMessage email in emails)
            await emailPublisher.PublishAsync(email);

        return await GetByIdAsync(loanId);
    }

    private BaseLoanState GetState(LoanStatus status) => status switch
    {
        LoanStatus.Pending => new PendingLoanState(Database, reservationService),
        LoanStatus.Approved => new ApprovedLoanState(Database, reservationService),
        LoanStatus.Borrowed => new BorrowedLoanState(Database, reservationService, fineSettings),
        _ => new ClosedLoanState(status, Database, reservationService),
    };
}
