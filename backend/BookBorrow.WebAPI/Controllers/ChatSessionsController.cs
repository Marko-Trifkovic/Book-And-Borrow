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
public class ChatSessionsController(IChatService service) : ControllerBase
{
    [HttpGet]
    public Task<PagedResult<ChatSessionResponse>> Get([FromQuery] ChatSessionSearchObject search)
    {
        search.UserId = User.GetUserId();

        return service.GetAsync(search);
    }

    [HttpPost]
    public Task<ChatSessionResponse> Create() => service.CreateAsync(User.GetUserId());

    [HttpGet("{id:int}/messages")]
    public Task<List<ChatMessageResponse>> GetMessages(int id) => service.GetMessagesAsync(User.GetUserId(), id);

    [HttpPost("{id:int}/messages")]
    public Task<ChatMessageResponse> SendMessage(int id, [FromBody] ChatMessageRequest request) =>
        service.SendMessageAsync(User.GetUserId(), id, request.Content);

    [HttpDelete("{id:int}")]
    public async Task<IActionResult> Delete(int id)
    {
        await service.DeleteAsync(User.GetUserId(), id);

        return NoContent();
    }
}
