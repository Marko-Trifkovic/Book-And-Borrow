using System.ComponentModel.DataAnnotations;

namespace BookBorrow.Model.Requests;

public class ReviewUpdateRequest
{
    [Range(1, 5, ErrorMessage = "Ocjena mora biti između 1 i 5.")]
    public int Rating { get; set; }

    [MaxLength(1000, ErrorMessage = "Komentar može imati najviše 1000 znakova.")]
    public string? Comment { get; set; }
}

public class ReviewInsertRequest : ReviewUpdateRequest
{
    [Range(1, int.MaxValue, ErrorMessage = "Knjiga je obavezna.")]
    public int BookId { get; set; }
}
