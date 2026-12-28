using BookBorrow.Model.Enums;

namespace BookBorrow.Model.Responses;

public class BookResponse
{
    public int Id { get; set; }
    public string Title { get; set; } = null!;
    public string? Isbn { get; set; }
    public List<int> AuthorIds { get; set; } = [];
    public string AuthorName { get; set; } = null!;
    public int PublisherId { get; set; }
    public string PublisherName { get; set; } = null!;
    public int CategoryId { get; set; }
    public string CategoryName { get; set; } = null!;
    public int PublicationYear { get; set; }
    public string? Description { get; set; }
    public byte[]? CoverImage { get; set; }
    public double? AverageRating { get; set; }
    public int ReviewCount { get; set; }
    public int TotalCopies { get; set; }
    public int AvailableCopies { get; set; }
}

public class BookCopyResponse
{
    public int Id { get; set; }
    public int BookId { get; set; }
    public string BookTitle { get; set; } = null!;
    public string InventoryCode { get; set; } = null!;
    public BookCopyStatus Status { get; set; }
}

public class IsbnLookupResponse
{
    public string Isbn { get; set; } = null!;
    public string Title { get; set; } = null!;
    public List<int> AuthorIds { get; set; } = [];
    public List<string> MissingAuthorNames { get; set; } = [];
    public string? PublisherName { get; set; }
    public int? PublisherId { get; set; }
    public int? PublicationYear { get; set; }
    public byte[]? CoverImage { get; set; }
}
