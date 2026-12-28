using BookBorrow.Model.Enums;

namespace BookBorrow.Model.Responses;

public class LoanResponse
{
    public int Id { get; set; }
    public int UserId { get; set; }
    public string UserFullName { get; set; } = null!;
    public string UserEmail { get; set; } = null!;
    public int BookId { get; set; }
    public string BookTitle { get; set; } = null!;
    public int? BookCopyId { get; set; }
    public string? InventoryCode { get; set; }
    public LoanStatus Status { get; set; }
    public DateTime RequestedAt { get; set; }
    public DateTime? ApprovedAt { get; set; }
    public DateTime? BorrowedAt { get; set; }
    public DateTime? DueDate { get; set; }
    public DateTime? ReturnedAt { get; set; }
    public string? RejectionReason { get; set; }
    public bool IsOverdue { get; set; }
    public decimal? FineAmount { get; set; }
    public string? PickupCode { get; set; }
    public List<string> AllowedActions { get; set; } = [];
}

public class FineResponse
{
    public int Id { get; set; }
    public int LoanId { get; set; }
    public int UserId { get; set; }
    public string UserFullName { get; set; } = null!;
    public string BookTitle { get; set; } = null!;
    public DateTime DueDate { get; set; }
    public DateTime ReturnedAt { get; set; }
    public int DaysLate { get; set; }
    public decimal Amount { get; set; }
    public DateTime CreatedAt { get; set; }
    public DateTime? PaidAt { get; set; }
}

public class LoanStatusHistoryResponse
{
    public LoanStatus? FromStatus { get; set; }
    public LoanStatus ToStatus { get; set; }
    public int ChangedByUserId { get; set; }
    public string ChangedByName { get; set; } = null!;
    public DateTime ChangedAt { get; set; }
    public string? Reason { get; set; }
}

public class ReservationResponse
{
    public int Id { get; set; }
    public int UserId { get; set; }
    public string UserFullName { get; set; } = null!;
    public int BookId { get; set; }
    public string BookTitle { get; set; } = null!;
    public int? BookCopyId { get; set; }
    public string? InventoryCode { get; set; }
    public ReservationStatus Status { get; set; }
    public DateTime CreatedAt { get; set; }
    public DateTime? NotifiedAt { get; set; }
    public DateTime? ExpiresAt { get; set; }
}
