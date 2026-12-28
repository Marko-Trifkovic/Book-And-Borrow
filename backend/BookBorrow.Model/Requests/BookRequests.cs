using System.ComponentModel.DataAnnotations;
using BookBorrow.Model.Enums;
using BookBorrow.Model.Validation;

namespace BookBorrow.Model.Requests;

public class BookUpsertRequest
{
    [Required(ErrorMessage = "Naslov je obavezan.")]
    [MaxLength(200, ErrorMessage = "Naslov može imati najviše 200 znakova.")]
    public string Title { get; set; } = null!;

    [RegularExpression(IsbnFormat.Pattern, ErrorMessage = IsbnFormat.Message)]
    public string? Isbn { get; set; }

    [Required(ErrorMessage = "Odaberite bar jednog autora.")]
    [MinLength(1, ErrorMessage = "Odaberite bar jednog autora.")]
    [MaxLength(10, ErrorMessage = "Knjiga može imati najviše 10 autora.")]
    public List<int> AuthorIds { get; set; } = [];

    [Range(1, int.MaxValue, ErrorMessage = "Izdavač je obavezan.")]
    public int PublisherId { get; set; }

    [Range(1, int.MaxValue, ErrorMessage = "Kategorija je obavezna.")]
    public int CategoryId { get; set; }

    [Range(1000, 9999, ErrorMessage = "Godina izdanja nije ispravna.")]
    public int PublicationYear { get; set; }

    [MaxLength(2000, ErrorMessage = "Opis može imati najviše 2000 znakova.")]
    public string? Description { get; set; }

    [ImageFile]
    public byte[]? CoverImage { get; set; }
}

public static class IsbnFormat
{
    public const string Pattern = @"^(\d{9}[\dX]|\d{13})$";
    public const string Message = "ISBN mora imati 10 ili 13 cifara, bez crtica (zadnji znak ISBN-10 može biti X).";
}

public class BookInsertRequest : BookUpsertRequest
{
    [Range(0, 100, ErrorMessage = "Broj primjeraka mora biti između 0 i 100.")]
    public int CopyCount { get; set; }
}

public class BookCopyInsertRequest
{
    [Range(1, int.MaxValue, ErrorMessage = "Knjiga je obavezna.")]
    public int BookId { get; set; }

    [Required(ErrorMessage = "Inventarni broj je obavezan.")]
    [MaxLength(20, ErrorMessage = "Inventarni broj može imati najviše 20 znakova.")]
    public string InventoryCode { get; set; } = null!;
}

public class BookCopyUpdateRequest
{
    [Required(ErrorMessage = "Inventarni broj je obavezan.")]
    [MaxLength(20, ErrorMessage = "Inventarni broj može imati najviše 20 znakova.")]
    public string InventoryCode { get; set; } = null!;

    public BookCopyStatus Status { get; set; }
}
