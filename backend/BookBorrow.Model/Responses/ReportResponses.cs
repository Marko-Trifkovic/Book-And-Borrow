namespace BookBorrow.Model.Responses;

public class ReportSummaryResponse
{
    public int TotalLoans { get; set; }
    public int ReturnedLoans { get; set; }
    public double? AverageLoanDays { get; set; }
    public double OverduePercentage { get; set; }
    public decimal CollectedFines { get; set; }
    public List<MostBorrowedBookResponse> MostBorrowedBooks { get; set; } = [];
    public List<MonthlyLoansResponse> LoansByMonth { get; set; } = [];
}

public class MostBorrowedBookResponse
{
    public string Title { get; set; } = null!;
    public string AuthorName { get; set; } = null!;
    public int LoanCount { get; set; }
}

public class MonthlyLoansResponse
{
    public int Year { get; set; }
    public int Month { get; set; }
    public int LoanCount { get; set; }
    public int OverdueCount { get; set; }
}
