using System.ComponentModel.DataAnnotations;

namespace BookBorrow.Model.Requests;

public class CountryUpsertRequest
{
    [Required(ErrorMessage = "Naziv države je obavezan.")]
    [MaxLength(100, ErrorMessage = "Naziv države može imati najviše 100 znakova.")]
    public string Name { get; set; } = null!;
}

public class CityUpsertRequest
{
    [Required(ErrorMessage = "Naziv grada je obavezan.")]
    [MaxLength(100, ErrorMessage = "Naziv grada može imati najviše 100 znakova.")]
    public string Name { get; set; } = null!;

    [Range(1, int.MaxValue, ErrorMessage = "Država je obavezna.")]
    public int CountryId { get; set; }
}

public class AuthorUpsertRequest
{
    [Required(ErrorMessage = "Ime autora je obavezno.")]
    [MaxLength(100, ErrorMessage = "Ime autora može imati najviše 100 znakova.")]
    public string FirstName { get; set; } = null!;

    [Required(ErrorMessage = "Prezime autora je obavezno.")]
    [MaxLength(100, ErrorMessage = "Prezime autora može imati najviše 100 znakova.")]
    public string LastName { get; set; } = null!;
}

public class PublisherUpsertRequest
{
    [Required(ErrorMessage = "Naziv izdavača je obavezan.")]
    [MaxLength(150, ErrorMessage = "Naziv izdavača može imati najviše 150 znakova.")]
    public string Name { get; set; } = null!;
}
