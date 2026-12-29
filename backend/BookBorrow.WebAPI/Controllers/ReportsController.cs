using BookBorrow.Model;
using BookBorrow.Model.Requests;
using BookBorrow.Model.Responses;
using BookBorrow.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace BookBorrow.WebAPI.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize(Roles = Roles.Admin)]
public class ReportsController(IReportService service) : ControllerBase
{
    [HttpGet("summary")]
    public Task<ReportSummaryResponse> Summary([FromQuery] ReportPeriodRequest request) =>
        service.GetSummaryAsync(request.DateFrom!.Value, request.DateTo!.Value);

    [HttpGet("most-borrowed-books")]
    public async Task<FileContentResult> MostBorrowedBooks([FromQuery] ReportPeriodRequest request) =>
        File(await service.CreateMostBorrowedBooksAsync(request.DateFrom!.Value, request.DateTo!.Value), "application/pdf", "najcesce-posudjivane-knjige.pdf");

    [HttpGet("active-loans")]
    public async Task<FileContentResult> ActiveLoans() =>
        File(await service.CreateActiveLoansAsync(), "application/pdf", "aktivne-posudbe.pdf");
}
