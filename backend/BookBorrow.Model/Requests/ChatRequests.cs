using System.ComponentModel.DataAnnotations;

namespace BookBorrow.Model.Requests;

public class ChatMessageRequest
{
    [Required(ErrorMessage = "Poruka je obavezna.")]
    [MaxLength(500, ErrorMessage = "Poruka može imati najviše 500 znakova.")]
    public string Content { get; set; } = null!;
}
