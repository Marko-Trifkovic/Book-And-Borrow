using BookBorrow.Model.Requests;
using BookBorrow.Model.Responses;
using BookBorrow.Model.SearchObjects;

namespace BookBorrow.Services;

public interface IService<TModel, TSearch> where TSearch : BaseSearchObject
{
    Task<PagedResult<TModel>> GetAsync(TSearch search);
    Task<TModel> GetByIdAsync(int id);
}

public interface ICRUDService<TModel, TSearch, TInsert, TUpdate> : IService<TModel, TSearch> where TSearch : BaseSearchObject
{
    Task<TModel> CreateAsync(TInsert request);
    Task<TModel> UpdateAsync(int id, TUpdate request);
    Task DeleteAsync(int id);
}

public interface ICategoryService : ICRUDService<CategoryResponse, BaseSearchObject, CategoryUpsertRequest, CategoryUpsertRequest>;

public interface IAuthService
{
    Task<UserResponse> RegisterAsync(RegisterRequest request);
    Task<UserResponse> LoginAsync(LoginRequest request);
    Task<UserResponse> GetUserAsync(int userId);
    Task ChangePasswordAsync(int userId, ChangePasswordRequest request);
    Task<string?> CreatePasswordResetTokenAsync(string email);
    Task ResetPasswordAsync(ResetPasswordRequest request);
    Task RevokeTokenAsync(int userId, string jti, DateTime expiresAt);
    Task<bool> IsTokenValidAsync(int userId, string jti);
}

public interface ICountryService : ICRUDService<CountryResponse, BaseSearchObject, CountryUpsertRequest, CountryUpsertRequest>;

public interface ICityService : ICRUDService<CityResponse, CitySearchObject, CityUpsertRequest, CityUpsertRequest>;

public interface IAuthorService : ICRUDService<AuthorResponse, BaseSearchObject, AuthorUpsertRequest, AuthorUpsertRequest>;

public interface IPublisherService : ICRUDService<PublisherResponse, BaseSearchObject, PublisherUpsertRequest, PublisherUpsertRequest>;

public interface IBookService : ICRUDService<BookResponse, BookSearchObject, BookInsertRequest, BookUpsertRequest>
{
    Task<byte[]> GetImageAsync(int id);
    Task<IsbnLookupResponse> LookupIsbnAsync(string isbn);
}

public interface IBookCopyService : ICRUDService<BookCopyResponse, BookCopySearchObject, BookCopyInsertRequest, BookCopyUpdateRequest>;

public interface INewsService : ICRUDService<NewsResponse, BaseSearchObject, NewsInsertRequest, NewsUpdateRequest>
{
    Task<byte[]> GetImageAsync(int id);
}

public interface IUserService : IService<UserResponse, UserSearchObject>
{
    Task<byte[]> GetImageAsync(int id);
    Task<UserResponse> UpdateProfileAsync(int userId, UserProfileUpdateRequest request);
    Task<UserResponse> SetActiveAsync(int adminUserId, int userId, bool isActive);
}

public interface IReviewService : IService<ReviewResponse, ReviewSearchObject>
{
    Task<ReviewResponse> CreateAsync(int userId, ReviewInsertRequest request);
    Task<ReviewResponse> UpdateAsync(int userId, int reviewId, ReviewUpdateRequest request);
    Task DeleteAsync(int userId, bool isAdmin, int reviewId);
}

public interface IWishlistService : IService<WishlistItemResponse, WishlistSearchObject>
{
    Task<WishlistItemResponse> AddAsync(int userId, int bookId);
    Task RemoveAsync(int userId, int bookId);
}

public interface INotificationService : IService<NotificationResponse, NotificationSearchObject>
{
    Task MarkAsReadAsync(int userId, int notificationId);
    Task MarkAllAsReadAsync(int userId);
}

public interface IChatService : IService<ChatSessionResponse, ChatSessionSearchObject>
{
    Task<ChatSessionResponse> CreateAsync(int userId);
    Task<List<ChatMessageResponse>> GetMessagesAsync(int userId, int sessionId);
    Task<ChatMessageResponse> SendMessageAsync(int userId, int sessionId, string content);
    Task DeleteAsync(int userId, int sessionId);
}

public interface ILoanService : IService<LoanResponse, LoanSearchObject>
{
    Task<LoanResponse> CreateAsync(int userId, LoanInsertRequest request);
    Task<LoanResponse> ApproveAsync(int adminUserId, int loanId);
    Task<LoanResponse> RejectAsync(int adminUserId, int loanId, string reason);
    Task<LoanResponse> PickupAsync(int adminUserId, int loanId);
    Task<LoanResponse> PickupByCodeAsync(int adminUserId, string code);
    Task<LoanResponse> ReturnAsync(int adminUserId, int loanId);
    Task<LoanResponse> CancelAsync(int userId, bool isAdmin, int loanId);
    Task<List<LoanStatusHistoryResponse>> GetHistoryAsync(int loanId);
}

public interface IFineService : IService<FineResponse, FineSearchObject>
{
    Task<FineResponse> PayAsync(int fineId);
}

public interface IReservationService : IService<ReservationResponse, ReservationSearchObject>
{
    Task<ReservationResponse> CreateAsync(int userId, ReservationInsertRequest request);
    Task<ReservationResponse> CancelAsync(int userId, bool isAdmin, int reservationId);
    Task<BookBorrow.Model.Messages.EmailMessage?> ReleaseCopyAsync(BookBorrow.Services.Database.BookCopy copy);
    Task<int> ExpireOverdueAsync();
}
