namespace BookBorrow.Model.Responses;

public class NewsResponse
{
    public int Id { get; set; }
    public string Title { get; set; } = null!;
    public string Body { get; set; } = null!;
    public byte[]? Image { get; set; }
    public DateTime PublishedAt { get; set; }
    public int AuthorUserId { get; set; }
    public string AuthorName { get; set; } = null!;
}

public class ReviewResponse
{
    public int Id { get; set; }
    public int UserId { get; set; }
    public string Username { get; set; } = null!;
    public int BookId { get; set; }
    public string BookTitle { get; set; } = null!;
    public int Rating { get; set; }
    public string? Comment { get; set; }
    public DateTime CreatedAt { get; set; }
}

public class WishlistItemResponse
{
    public int Id { get; set; }
    public int BookId { get; set; }
    public string BookTitle { get; set; } = null!;
    public string AuthorName { get; set; } = null!;
    public double? AverageRating { get; set; }
    public int AvailableCopies { get; set; }
    public DateTime AddedAt { get; set; }
}

public class NotificationResponse
{
    public int Id { get; set; }
    public string Title { get; set; } = null!;
    public string Body { get; set; } = null!;
    public bool IsRead { get; set; }
    public DateTime CreatedAt { get; set; }
}
