using BookBorrow.Model.Enums;

namespace BookBorrow.Model.Responses;

public class ChatSessionResponse
{
    public int Id { get; set; }
    public string Title { get; set; } = null!;
    public DateTime CreatedAt { get; set; }
    public int MessageCount { get; set; }
    public string? LastMessage { get; set; }
}

public class ChatMessageResponse
{
    public int Id { get; set; }
    public ChatMessageRole Role { get; set; }
    public string Content { get; set; } = null!;
    public DateTime CreatedAt { get; set; }
}
