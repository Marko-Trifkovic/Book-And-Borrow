using BookBorrow.Model;
using BookBorrow.Model.Requests;
using BookBorrow.Model.Responses;
using BookBorrow.Model.SearchObjects;
using BookBorrow.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace BookBorrow.WebAPI.Controllers;

public class ReviewsController(IReviewService service) : BaseController<ReviewResponse, ReviewSearchObject>(service)
{
    [HttpPost]
    public Task<ReviewResponse> Create([FromBody] ReviewInsertRequest request) => service.CreateAsync(User.GetUserId(), request);

    [HttpPut("{id:int}")]
    public Task<ReviewResponse> Update(int id, [FromBody] ReviewUpdateRequest request) => service.UpdateAsync(User.GetUserId(), id, request);

    [HttpDelete("{id:int}")]
    public async Task<IActionResult> Delete(int id)
    {
        await service.DeleteAsync(User.GetUserId(), User.IsInRole(Roles.Admin), id);

        return NoContent();
    }
}

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class WishlistController(IWishlistService service) : ControllerBase
{
    [HttpGet]
    public Task<PagedResult<WishlistItemResponse>> Get([FromQuery] WishlistSearchObject search)
    {
        search.UserId = User.GetUserId();

        return service.GetAsync(search);
    }

    [HttpPost("{bookId:int}")]
    public Task<WishlistItemResponse> Add(int bookId) => service.AddAsync(User.GetUserId(), bookId);

    [HttpDelete("{bookId:int}")]
    public async Task<IActionResult> Remove(int bookId)
    {
        await service.RemoveAsync(User.GetUserId(), bookId);

        return NoContent();
    }
}

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class NotificationsController(INotificationService service) : ControllerBase
{
    [HttpGet]
    public Task<PagedResult<NotificationResponse>> Get([FromQuery] NotificationSearchObject search)
    {
        search.UserId = User.GetUserId();

        return service.GetAsync(search);
    }

    [HttpPut("{id:int}/read")]
    public async Task<IActionResult> MarkAsRead(int id)
    {
        await service.MarkAsReadAsync(User.GetUserId(), id);

        return NoContent();
    }

    [HttpPut("read-all")]
    public async Task<IActionResult> MarkAllAsRead()
    {
        await service.MarkAllAsReadAsync(User.GetUserId());

        return NoContent();
    }
}
