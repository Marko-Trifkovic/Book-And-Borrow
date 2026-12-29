using BookBorrow.Model;
using BookBorrow.Model.Enums;
using BookBorrow.Model.Exceptions;
using BookBorrow.Model.Requests;
using BookBorrow.Model.Responses;
using BookBorrow.Model.SearchObjects;
using BookBorrow.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace BookBorrow.WebAPI.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class LoansController(ILoanService service) : ControllerBase
{
    [HttpGet]
    public async Task<PagedResult<LoanResponse>> Get([FromQuery] LoanSearchObject search)
    {
        if (!User.IsInRole(Roles.Admin))
            search.UserId = User.GetUserId();

        PagedResult<LoanResponse> result = await service.GetAsync(search);
        foreach (LoanResponse loan in result.Items)
            LimitActionsToRole(loan);

        return result;
    }

    [HttpGet("{id:int}")]
    public async Task<LoanResponse> GetById(int id)
    {
        LoanResponse loan = await service.GetByIdAsync(id);
        if (!User.IsInRole(Roles.Admin) && loan.UserId != User.GetUserId())
            throw new NotFoundException("Posudba ne postoji.");

        return LimitActionsToRole(loan);
    }

    [HttpGet("{id:int}/history")]
    [Authorize(Roles = Roles.Admin)]
    public Task<List<LoanStatusHistoryResponse>> GetHistory(int id) => service.GetHistoryAsync(id);

    [HttpPost]
    public async Task<LoanResponse> Create([FromBody] LoanInsertRequest request) =>
        LimitActionsToRole(await service.CreateAsync(User.GetUserId(), request));

    [HttpPut("{id:int}/approve")]
    [Authorize(Roles = Roles.Admin)]
    public Task<LoanResponse> Approve(int id) => service.ApproveAsync(User.GetUserId(), id);

    [HttpPut("{id:int}/reject")]
    [Authorize(Roles = Roles.Admin)]
    public Task<LoanResponse> Reject(int id, [FromBody] LoanRejectRequest request) => service.RejectAsync(User.GetUserId(), id, request.Reason);

    [HttpPut("{id:int}/pickup")]
    [Authorize(Roles = Roles.Admin)]
    public Task<LoanResponse> Pickup(int id) => service.PickupAsync(User.GetUserId(), id);

    [HttpPut("pickup-by-code")]
    [Authorize(Roles = Roles.Admin)]
    public Task<LoanResponse> PickupByCode([FromBody] LoanPickupCodeRequest request) => service.PickupByCodeAsync(User.GetUserId(), request.Code);

    [HttpPut("{id:int}/return")]
    [Authorize(Roles = Roles.Admin)]
    public Task<LoanResponse> Return(int id) => service.ReturnAsync(User.GetUserId(), id);

    [HttpPut("{id:int}/cancel")]
    public async Task<LoanResponse> Cancel(int id) =>
        LimitActionsToRole(await service.CancelAsync(User.GetUserId(), User.IsInRole(Roles.Admin), id));

    private LoanResponse LimitActionsToRole(LoanResponse loan)
    {
        if (!User.IsInRole(Roles.Admin))
            loan.AllowedActions = loan.Status == LoanStatus.Pending ? ["Cancel"] : [];

        return loan;
    }
}

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class ReservationsController(IReservationService service) : ControllerBase
{
    [HttpGet]
    public Task<PagedResult<ReservationResponse>> Get([FromQuery] ReservationSearchObject search)
    {
        if (!User.IsInRole(Roles.Admin))
            search.UserId = User.GetUserId();

        return service.GetAsync(search);
    }

    [HttpPost]
    public Task<ReservationResponse> Create([FromBody] ReservationInsertRequest request) => service.CreateAsync(User.GetUserId(), request);

    [HttpPut("{id:int}/cancel")]
    public Task<ReservationResponse> Cancel(int id) => service.CancelAsync(User.GetUserId(), User.IsInRole(Roles.Admin), id);
}

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class FinesController(IFineService service) : ControllerBase
{
    [HttpGet]
    public Task<PagedResult<FineResponse>> Get([FromQuery] FineSearchObject search)
    {
        if (!User.IsInRole(Roles.Admin))
            search.UserId = User.GetUserId();

        return service.GetAsync(search);
    }

    [HttpPut("{id:int}/pay")]
    [Authorize(Roles = Roles.Admin)]
    public Task<FineResponse> Pay(int id) => service.PayAsync(id);
}
