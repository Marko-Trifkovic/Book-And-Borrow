using BookBorrow.Model.Exceptions;
using BookBorrow.Model.Requests;
using BookBorrow.Model.Responses;
using BookBorrow.Model.SearchObjects;
using BookBorrow.Services.Database;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;

namespace BookBorrow.Services;

public class UserService(BookBorrowDbContext database, IMapper mapper)
    : BaseService<UserResponse, UserSearchObject, User>(database, mapper), IUserService
{
    public override async Task<PagedResult<UserResponse>> GetAsync(UserSearchObject search)
    {
        PagedResult<UserResponse> result = await base.GetAsync(search);
        foreach (UserResponse user in result.Items)
            user.Image = null;

        return result;
    }

    public async Task<byte[]> GetImageAsync(int id) =>
        await Database.Users.Where(user => user.Id == id).Select(user => user.Image).FirstOrDefaultAsync()
            ?? throw new NotFoundException("Korisnik nema sliku.");

    protected override IQueryable<User> AddIncludes(IQueryable<User> query) => query
        .Include(user => user.City)
        .Include(user => user.UserRoles).ThenInclude(userRole => userRole.Role);

    protected override IQueryable<User> ApplyFilter(IQueryable<User> query, UserSearchObject search)
    {
        if (!string.IsNullOrWhiteSpace(search.FTS))
        {
            query = query.Where(user => (user.FirstName + " " + user.LastName).Contains(search.FTS)
                || user.Username.Contains(search.FTS)
                || user.Email.Contains(search.FTS));
        }
        if (search.IsActive != null)
            query = query.Where(user => user.IsActive == search.IsActive);
        if (search.Role != null)
            query = query.Where(user => user.UserRoles.Any(userRole => userRole.Role.Name == search.Role));

        return query;
    }

    protected override UserResponse MapToResponse(User user)
    {
        UserResponse response = base.MapToResponse(user);
        response.Roles = user.UserRoles.Select(userRole => userRole.Role.Name).ToList();

        return response;
    }

    public async Task<UserResponse> UpdateProfileAsync(int userId, UserProfileUpdateRequest request)
    {
        User user = await Database.Users.FindAsync(userId) ?? throw new NotFoundException("Korisnik ne postoji.");
        if (await Database.Users.AnyAsync(other => other.Email == request.Email && other.Id != userId))
            throw new BusinessException("Korisnik sa ovom e-mail adresom već postoji.");
        if (!await Database.Cities.AnyAsync(city => city.Id == request.CityId))
            throw new BusinessException("Odabrani grad ne postoji.");

        user.FirstName = request.FirstName;
        user.LastName = request.LastName;
        user.Email = request.Email;
        user.PhoneNumber = request.PhoneNumber;
        user.CityId = request.CityId;
        user.Image = request.Image;
        await Database.SaveChangesAsync();

        return await GetByIdAsync(userId);
    }

    public async Task<UserResponse> SetActiveAsync(int adminUserId, int userId, bool isActive)
    {
        if (adminUserId == userId)
            throw new BusinessException("Ne možete promijeniti status vlastitog računa.");

        User user = await Database.Users.FindAsync(userId) ?? throw new NotFoundException("Korisnik ne postoji.");
        user.IsActive = isActive;
        await Database.SaveChangesAsync();

        return await GetByIdAsync(userId);
    }
}
