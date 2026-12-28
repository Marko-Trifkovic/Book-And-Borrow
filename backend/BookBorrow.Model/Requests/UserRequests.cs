using System.ComponentModel.DataAnnotations;
using BookBorrow.Model.Validation;

namespace BookBorrow.Model.Requests;

public class UserProfileUpdateRequest
{
    [Required(ErrorMessage = "Ime je obavezno.")]
    [MaxLength(100, ErrorMessage = "Ime može imati najviše 100 znakova.")]
    public string FirstName { get; set; } = null!;

    [Required(ErrorMessage = "Prezime je obavezno.")]
    [MaxLength(100, ErrorMessage = "Prezime može imati najviše 100 znakova.")]
    public string LastName { get; set; } = null!;

    [Required(ErrorMessage = "E-mail je obavezan.")]
    [EmailAddress(ErrorMessage = "E-mail adresa nije ispravna.")]
    [MaxLength(150, ErrorMessage = "E-mail može imati najviše 150 znakova.")]
    public string Email { get; set; } = null!;

    [Phone(ErrorMessage = "Broj telefona nije ispravan.")]
    [MaxLength(30, ErrorMessage = "Broj telefona može imati najviše 30 znakova.")]
    public string? PhoneNumber { get; set; }

    [Range(1, int.MaxValue, ErrorMessage = "Grad je obavezan.")]
    public int CityId { get; set; }

    [ImageFile]
    public byte[]? Image { get; set; }
}

public class UserStatusRequest
{
    public bool IsActive { get; set; }
}
