using BookBorrow.Model.Enums;
using BookBorrow.Model.Exceptions;
using BookBorrow.Model.Responses;
using BookBorrow.Services.Database;
using Microsoft.EntityFrameworkCore;
using QuestPDF.Fluent;
using QuestPDF.Helpers;
using QuestPDF.Infrastructure;

namespace BookBorrow.Services;

public interface IReportService
{
    Task<ReportSummaryResponse> GetSummaryAsync(DateOnly dateFrom, DateOnly dateTo);
    Task<byte[]> CreateMostBorrowedBooksAsync(DateOnly dateFrom, DateOnly dateTo);
    Task<byte[]> CreateActiveLoansAsync();
}

public class ReportService(BookBorrowDbContext database) : IReportService
{
    private const int MostBorrowedLimit = 10;

    public async Task<ReportSummaryResponse> GetSummaryAsync(DateOnly dateFrom, DateOnly dateTo)
    {
        (DateTime periodStart, DateTime periodEnd) = GetPeriod(dateFrom, dateTo);
        DateTime now = DateTime.UtcNow;
        List<LoanDates> loans = await database.Loans
            .Where(loan => loan.BorrowedAt >= periodStart && loan.BorrowedAt <= periodEnd)
            .Select(loan => new LoanDates
            {
                BorrowedAt = loan.BorrowedAt!.Value,
                ReturnedAt = loan.ReturnedAt,
                IsOverdue = (loan.ReturnedAt ?? now) > loan.DueDate,
            })
            .ToListAsync();
        List<LoanDates> returnedLoans = loans.Where(loan => loan.ReturnedAt != null).ToList();
        ILookup<(int, int), LoanDates> loansByMonth = loans.ToLookup(loan => (loan.BorrowedAt.Year, loan.BorrowedAt.Month));
        DateOnly firstMonth = new DateOnly(dateFrom.Year, dateFrom.Month, 1);
        int monthCount = (dateTo.Year - dateFrom.Year) * 12 + dateTo.Month - dateFrom.Month + 1;

        return new ReportSummaryResponse
        {
            TotalLoans = loans.Count,
            ReturnedLoans = returnedLoans.Count,
            AverageLoanDays = returnedLoans.Count == 0 ? null : Math.Round(returnedLoans.Average(loan => (loan.ReturnedAt!.Value - loan.BorrowedAt).TotalDays), 1),
            OverduePercentage = loans.Count == 0 ? 0 : Math.Round(100.0 * loans.Count(loan => loan.IsOverdue) / loans.Count, 1),
            CollectedFines = await database.Fines.Where(fine => fine.PaidAt >= periodStart && fine.PaidAt <= periodEnd).SumAsync(fine => fine.Amount),
            MostBorrowedBooks = await GetMostBorrowedBooksAsync(periodStart, periodEnd),
            LoansByMonth = Enumerable.Range(0, monthCount)
                .Select(firstMonth.AddMonths)
                .Select(month => new MonthlyLoansResponse
                {
                    Year = month.Year,
                    Month = month.Month,
                    LoanCount = loansByMonth[(month.Year, month.Month)].Count(),
                    OverdueCount = loansByMonth[(month.Year, month.Month)].Count(loan => loan.IsOverdue),
                })
                .ToList(),
        };
    }

    public async Task<byte[]> CreateMostBorrowedBooksAsync(DateOnly dateFrom, DateOnly dateTo)
    {
        (DateTime periodStart, DateTime periodEnd) = GetPeriod(dateFrom, dateTo);
        int totalLoans = await database.Loans.CountAsync(loan => loan.BorrowedAt >= periodStart && loan.BorrowedAt <= periodEnd);
        List<MostBorrowedBookResponse> books = await GetMostBorrowedBooksAsync(periodStart, periodEnd);

        List<string[]> rows = books
            .Select((book, index) => new[] { $"{index + 1}.", book.Title, book.AuthorName, book.LoanCount.ToString() })
            .ToList();

        return CreatePdf(
            "Najčešće posuđivane knjige",
            $"Period: {dateFrom:dd.MM.yyyy} - {dateTo:dd.MM.yyyy} | Ukupno posudbi: {totalLoans}",
            ["Rb.", "Knjiga", "Autor", "Broj posudbi"],
            rows);
    }

    public async Task<byte[]> CreateActiveLoansAsync()
    {
        DateTime now = DateTime.UtcNow;
        List<ActiveLoan> loans = await database.Loans
            .Where(loan => loan.Status == LoanStatus.Borrowed)
            .OrderBy(loan => loan.DueDate)
            .Select(loan => new ActiveLoan
            {
                MemberName = loan.User.FirstName + " " + loan.User.LastName,
                Email = loan.User.Email,
                BookTitle = loan.Book.Title,
                InventoryCode = loan.BookCopy!.InventoryCode,
                BorrowedAt = loan.BorrowedAt!.Value,
                DueDate = loan.DueDate!.Value,
            })
            .ToListAsync();

        List<string[]> rows = loans
            .Select(loan => new[]
            {
                loan.MemberName,
                loan.Email,
                $"{loan.BookTitle} ({loan.InventoryCode})",
                $"{loan.BorrowedAt:dd.MM.yyyy}",
                $"{loan.DueDate:dd.MM.yyyy}",
                loan.DueDate < now ? Math.Ceiling((now - loan.DueDate).TotalDays).ToString() : "-",
            })
            .ToList();

        return CreatePdf(
            "Aktivne i zakašnjele posudbe",
            $"Aktivnih: {loans.Count} | Zakašnjelih: {loans.Count(loan => loan.DueDate < now)}",
            ["Član", "E-mail", "Knjiga", "Posuđeno", "Rok", "Dana kašnjenja"],
            rows);
    }

    private static (DateTime Start, DateTime End) GetPeriod(DateOnly dateFrom, DateOnly dateTo)
    {
        if (dateFrom > dateTo)
            throw new BusinessException("Početni datum ne može biti nakon krajnjeg datuma.");

        return (dateFrom.ToDateTime(TimeOnly.MinValue), dateTo.ToDateTime(TimeOnly.MaxValue));
    }

    private async Task<List<MostBorrowedBookResponse>> GetMostBorrowedBooksAsync(DateTime periodStart, DateTime periodEnd)
    {
        List<BookLoanCount> books = await database.Books
            .Select(book => new BookLoanCount
            {
                Title = book.Title,
                Authors = book.Authors.ToList(),
                LoanCount = database.Loans.Count(loan => loan.BookId == book.Id && loan.BorrowedAt >= periodStart && loan.BorrowedAt <= periodEnd),
            })
            .Where(book => book.LoanCount > 0)
            .OrderByDescending(book => book.LoanCount)
            .ThenBy(book => book.Title)
            .Take(MostBorrowedLimit)
            .ToListAsync();

        return books
            .Select(book => new MostBorrowedBookResponse { Title = book.Title, AuthorName = BookService.FormatAuthors(book.Authors), LoanCount = book.LoanCount })
            .ToList();
    }

    private static byte[] CreatePdf(string title, string summary, string[] headers, List<string[]> rows) =>
        Document.Create(document => document.Page(page =>
        {
            page.Size(PageSizes.A4);
            page.Margin(40);
            page.DefaultTextStyle(style => style.FontSize(10));

            page.Header().PaddingBottom(15).Column(column =>
            {
                column.Item().Text("Book & Borrow").FontColor(Colors.Grey.Darken1);
                column.Item().Text(title).FontSize(18).Bold();
                column.Item().Text(summary);
                column.Item().Text($"Generisano: {DateTime.UtcNow:dd.MM.yyyy HH:mm} (UTC)").FontColor(Colors.Grey.Darken1);
            });

            page.Content().Table(table =>
            {
                table.ColumnsDefinition(columns =>
                {
                    foreach (string header in headers)
                        columns.RelativeColumn(header == "Rb." ? 1 : header is "Knjiga" or "E-mail" ? 5 : 3);
                });
                table.Header(tableHeader =>
                {
                    foreach (string header in headers)
                        tableHeader.Cell().Background(Colors.Grey.Lighten3).Padding(5).Text(header).Bold();
                });
                foreach (string cell in rows.SelectMany(row => row))
                    table.Cell().BorderBottom(1).BorderColor(Colors.Grey.Lighten2).Padding(5).Text(cell);
                if (rows.Count == 0)
                    table.Cell().ColumnSpan((uint)headers.Length).Padding(5).Text("Nema podataka za prikaz.");
            });

            page.Footer().AlignCenter().Text(text =>
            {
                text.CurrentPageNumber();
                text.Span(" / ");
                text.TotalPages();
            });
        })).GeneratePdf();

    private class LoanDates
    {
        public DateTime BorrowedAt { get; set; }
        public DateTime? ReturnedAt { get; set; }
        public bool IsOverdue { get; set; }
    }

    private class ActiveLoan
    {
        public string MemberName { get; set; } = null!;
        public string Email { get; set; } = null!;
        public string BookTitle { get; set; } = null!;
        public string InventoryCode { get; set; } = null!;
        public DateTime BorrowedAt { get; set; }
        public DateTime DueDate { get; set; }
    }

    private class BookLoanCount
    {
        public string Title { get; init; } = null!;
        public List<Author> Authors { get; init; } = [];
        public int LoanCount { get; init; }
    }
}
