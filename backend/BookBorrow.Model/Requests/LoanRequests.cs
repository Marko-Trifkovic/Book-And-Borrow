using System.ComponentModel.DataAnnotations;

namespace BookBorrow.Model.Requests;

public class LoanInsertRequest
{
    [Range(1, int.MaxValue, ErrorMessage = "Knjiga je obavezna.")]
    public int BookId { get; set; }

    public int? BookCopyId { get; set; }
}

public class LoanPickupCodeRequest
{
    [Required(ErrorMessage = "Kod za preuzimanje je obavezan.")]
    [RegularExpression("^[A-Za-z0-9]{8}$", ErrorMessage = "Kod za preuzimanje ima 8 slova i brojeva.")]
    public string Code { get; set; } = null!;
}

public class LoanRejectRequest
{
    [Required(ErrorMessage = "Razlog odbijanja je obavezan.")]
    [MaxLength(500, ErrorMessage = "Razlog može imati najviše 500 znakova.")]
    public string Reason { get; set; } = null!;
}

public class ReservationInsertRequest
{
    [Range(1, int.MaxValue, ErrorMessage = "Knjiga je obavezna.")]
    public int BookId { get; set; }
}
