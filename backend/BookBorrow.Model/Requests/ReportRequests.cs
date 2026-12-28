using System.ComponentModel.DataAnnotations;

namespace BookBorrow.Model.Requests;

public class ReportPeriodRequest
{
    [Required(ErrorMessage = "Početni datum je obavezan.")]
    public DateOnly? DateFrom { get; set; }

    [Required(ErrorMessage = "Krajnji datum je obavezan.")]
    public DateOnly? DateTo { get; set; }
}
