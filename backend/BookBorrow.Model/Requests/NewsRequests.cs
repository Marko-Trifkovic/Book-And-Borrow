using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;
using BookBorrow.Model.Validation;

namespace BookBorrow.Model.Requests;

public class NewsUpdateRequest
{
    [Required(ErrorMessage = "Naslov je obavezan.")]
    [MaxLength(200, ErrorMessage = "Naslov može imati najviše 200 znakova.")]
    public string Title { get; set; } = null!;

    [Required(ErrorMessage = "Tekst obavijesti je obavezan.")]
    [MaxLength(4000, ErrorMessage = "Tekst obavijesti može imati najviše 4000 znakova.")]
    public string Body { get; set; } = null!;

    [ImageFile]
    public byte[]? Image { get; set; }
}

public class NewsInsertRequest : NewsUpdateRequest
{
    [JsonIgnore]
    public int AuthorUserId { get; set; }
}
