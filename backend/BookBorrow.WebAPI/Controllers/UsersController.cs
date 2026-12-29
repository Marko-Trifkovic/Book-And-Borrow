using BookBorrow.Model;
using BookBorrow.Model.Requests;
using BookBorrow.Model.Responses;
using BookBorrow.Model.SearchObjects;
using BookBorrow.Model.Validation;
using BookBorrow.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace BookBorrow.WebAPI.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class UsersController(IUserService service) : ControllerBase
{
    [HttpGet]
    [Authorize(Roles = Roles.Admin)]
    public Task<PagedResult<UserResponse>> Get([FromQuery] UserSearchObject search) => service.GetAsync(search);

    [HttpGet("{id:int}")]
    [Authorize(Roles = Roles.Admin)]
    public Task<UserResponse> GetById(int id) => service.GetByIdAsync(id);

    [HttpGet("{id:int}/image")]
    [Authorize(Roles = Roles.Admin)]
    public async Task<FileContentResult> GetImage(int id)
    {
        byte[] image = await service.GetImageAsync(id);

        return File(image, ImageFileAttribute.GetMimeType(image) ?? "application/octet-stream");
    }

    [HttpPut("{id:int}/status")]
    [Authorize(Roles = Roles.Admin)]
    public Task<UserResponse> SetStatus(int id, [FromBody] UserStatusRequest request) => service.SetActiveAsync(User.GetUserId(), id, request.IsActive);

    [HttpPut("me")]
    public Task<UserResponse> UpdateProfile([FromBody] UserProfileUpdateRequest request) => service.UpdateProfileAsync(User.GetUserId(), request);
}
