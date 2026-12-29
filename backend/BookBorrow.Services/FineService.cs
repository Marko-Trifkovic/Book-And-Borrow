using BookBorrow.Model.Exceptions;
using BookBorrow.Model.Responses;
using BookBorrow.Model.SearchObjects;
using BookBorrow.Services.Database;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;

namespace BookBorrow.Services;

public record FineSettings(decimal DailyAmount);

public class FineService(BookBorrowDbContext database, IMapper mapper)
    : BaseService<FineResponse, FineSearchObject, Fine>(database, mapper), IFineService
{
    public static Fine? CreateForReturn(Loan loan, decimal dailyAmount)
    {
        int daysLate = (loan.ReturnedAt!.Value.Date - loan.DueDate!.Value.Date).Days;
        if (daysLate <= 0)
            return null;

        return new Fine { Loan = loan, DaysLate = daysLate, Amount = daysLate * dailyAmount, CreatedAt = loan.ReturnedAt.Value };
    }

    protected override IQueryable<Fine> AddIncludes(IQueryable<Fine> query) => query
        .Include(fine => fine.Loan).ThenInclude(loan => loan.User)
        .Include(fine => fine.Loan).ThenInclude(loan => loan.Book);

    protected override IQueryable<Fine> ApplyFilter(IQueryable<Fine> query, FineSearchObject search)
    {
        if (!string.IsNullOrWhiteSpace(search.FTS))
        {
            query = query.Where(fine => fine.Loan.Book.Title.Contains(search.FTS)
                || (fine.Loan.User.FirstName + " " + fine.Loan.User.LastName).Contains(search.FTS));
        }
        if (search.UserId != null)
            query = query.Where(fine => fine.Loan.UserId == search.UserId);
        if (search.IsPaid != null)
            query = query.Where(fine => (fine.PaidAt != null) == search.IsPaid);

        return query;
    }

    protected override FineResponse MapToResponse(Fine fine) => new FineResponse
    {
        Id = fine.Id,
        LoanId = fine.LoanId,
        UserId = fine.Loan.UserId,
        UserFullName = $"{fine.Loan.User.FirstName} {fine.Loan.User.LastName}",
        BookTitle = fine.Loan.Book.Title,
        DueDate = fine.Loan.DueDate!.Value,
        ReturnedAt = fine.Loan.ReturnedAt!.Value,
        DaysLate = fine.DaysLate,
        Amount = fine.Amount,
        CreatedAt = fine.CreatedAt,
        PaidAt = fine.PaidAt,
    };

    public async Task<FineResponse> PayAsync(int fineId)
    {
        Fine fine = await Database.Fines.FindAsync(fineId) ?? throw new NotFoundException("Kazna ne postoji.");
        if (fine.PaidAt != null)
            throw new BusinessException($"Kazna je već naplaćena {fine.PaidAt:dd.MM.yyyy}.");

        fine.PaidAt = DateTime.UtcNow;
        await Database.SaveChangesAsync();

        return await GetByIdAsync(fineId);
    }
}
