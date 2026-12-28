using BookBorrow.Model.Enums;

namespace BookBorrow.Model.SearchObjects;

public class CitySearchObject : BaseSearchObject
{
    public int? CountryId { get; set; }
}

public class BookSearchObject : BaseSearchObject
{
    public int? AuthorId { get; set; }
    public int? CategoryId { get; set; }
    public int? PublisherId { get; set; }
    public bool? IsAvailable { get; set; }
}

public class BookCopySearchObject : BaseSearchObject
{
    public int? BookId { get; set; }
    public BookCopyStatus? Status { get; set; }
}

public class UserSearchObject : BaseSearchObject
{
    public bool? IsActive { get; set; }
    public string? Role { get; set; }
}

public class ReviewSearchObject : BaseSearchObject
{
    public int? BookId { get; set; }
    public int? UserId { get; set; }
}

public class WishlistSearchObject : BaseSearchObject
{
    public int UserId { get; set; }
    public int? BookId { get; set; }
}

public class NotificationSearchObject : BaseSearchObject
{
    public int UserId { get; set; }
    public bool? IsRead { get; set; }
}

public class ChatSessionSearchObject : BaseSearchObject
{
    public int UserId { get; set; }
}

public class LoanSearchObject : BaseSearchObject
{
    public int? UserId { get; set; }
    public int? BookId { get; set; }
    public LoanStatus? Status { get; set; }
    public List<LoanStatus>? Statuses { get; set; }
    public bool? IsClosed { get; set; }
    public DateTime? RequestedFrom { get; set; }
    public DateTime? RequestedTo { get; set; }
    public DateTime? DueFrom { get; set; }
    public DateTime? DueTo { get; set; }
}

public class FineSearchObject : BaseSearchObject
{
    public int? UserId { get; set; }
    public bool? IsPaid { get; set; }
}

public class ReservationSearchObject : BaseSearchObject
{
    public int? UserId { get; set; }
    public int? BookId { get; set; }
    public ReservationStatus? Status { get; set; }
}
