using BookBorrow.Model.Enums;
using BookBorrow.Model.Exceptions;
using BookBorrow.Model.Requests;
using BookBorrow.Model.Responses;
using BookBorrow.Model.SearchObjects;
using BookBorrow.Services.Database;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;

namespace BookBorrow.Services;

public class ReviewService(BookBorrowDbContext database, IMapper mapper)
    : BaseService<ReviewResponse, ReviewSearchObject, Review>(database, mapper), IReviewService
{
    protected override IQueryable<Review> AddIncludes(IQueryable<Review> query) => query
        .Include(review => review.User)
        .Include(review => review.Book);

    protected override IQueryable<Review> ApplyFilter(IQueryable<Review> query, ReviewSearchObject search)
    {
        if (search.BookId != null)
            query = query.Where(review => review.BookId == search.BookId);
        if (search.UserId != null)
            query = query.Where(review => review.UserId == search.UserId);

        return query;
    }

    protected override ReviewResponse MapToResponse(Review review)
    {
        ReviewResponse response = base.MapToResponse(review);
        response.Username = review.User.Username;

        return response;
    }

    public async Task<ReviewResponse> CreateAsync(int userId, ReviewInsertRequest request)
    {
        if (!await Database.Loans.AnyAsync(loan => loan.UserId == userId && loan.BookId == request.BookId && loan.Status == LoanStatus.Completed))
            throw new BusinessException("Knjigu možete ocijeniti tek nakon što je posudite i vratite.");
        if (await Database.Reviews.AnyAsync(review => review.UserId == userId && review.BookId == request.BookId))
            throw new BusinessException("Već ste ocijenili ovu knjigu. Možete izmijeniti postojeću recenziju.");

        Review review = new Review
        {
            UserId = userId,
            BookId = request.BookId,
            Rating = request.Rating,
            Comment = request.Comment,
            CreatedAt = DateTime.UtcNow,
        };
        Database.Reviews.Add(review);
        await Database.SaveChangesAsync();

        return await GetByIdAsync(review.Id);
    }

    public async Task<ReviewResponse> UpdateAsync(int userId, int reviewId, ReviewUpdateRequest request)
    {
        Review review = await Database.Reviews.FirstOrDefaultAsync(review => review.Id == reviewId && review.UserId == userId)
            ?? throw new NotFoundException("Recenzija ne postoji.");

        review.Rating = request.Rating;
        review.Comment = request.Comment;
        await Database.SaveChangesAsync();

        return await GetByIdAsync(reviewId);
    }

    public async Task DeleteAsync(int userId, bool isAdmin, int reviewId)
    {
        int deletedCount = await Database.Reviews
            .Where(review => review.Id == reviewId && (isAdmin || review.UserId == userId))
            .ExecuteDeleteAsync();
        if (deletedCount == 0)
            throw new NotFoundException("Recenzija ne postoji.");
    }
}

public class WishlistService(BookBorrowDbContext database, IMapper mapper)
    : BaseService<WishlistItemResponse, WishlistSearchObject, WishlistItem>(database, mapper), IWishlistService
{
    protected override IQueryable<WishlistItem> AddIncludes(IQueryable<WishlistItem> query) => query
        .Include(item => item.Book).ThenInclude(book => book.Authors)
        .Include(item => item.Book).ThenInclude(book => book.Copies)
        .Include(item => item.Book).ThenInclude(book => book.Reviews);

    protected override IQueryable<WishlistItem> ApplyFilter(IQueryable<WishlistItem> query, WishlistSearchObject search)
    {
        query = query.Where(item => item.UserId == search.UserId);
        if (search.BookId != null)
            query = query.Where(item => item.BookId == search.BookId);
        if (!string.IsNullOrWhiteSpace(search.FTS))
            query = query.Where(item => item.Book.Title.Contains(search.FTS));

        return query;
    }

    protected override WishlistItemResponse MapToResponse(WishlistItem item)
    {
        WishlistItemResponse response = base.MapToResponse(item);
        response.AuthorName = BookService.FormatAuthors(item.Book.Authors);
        response.AverageRating = item.Book.Reviews.Count == 0 ? null : Math.Round(item.Book.Reviews.Average(review => review.Rating), 2);
        response.AvailableCopies = item.Book.Copies.Count(copy => copy.Status == BookCopyStatus.Available);

        return response;
    }

    public async Task<WishlistItemResponse> AddAsync(int userId, int bookId)
    {
        if (!await Database.Books.AnyAsync(book => book.Id == bookId))
            throw new NotFoundException("Knjiga ne postoji.");
        if (await Database.WishlistItems.AnyAsync(item => item.UserId == userId && item.BookId == bookId))
            throw new BusinessException("Knjiga je već na vašoj listi želja.");

        WishlistItem item = new WishlistItem { UserId = userId, BookId = bookId, AddedAt = DateTime.UtcNow };
        Database.WishlistItems.Add(item);
        await Database.SaveChangesAsync();

        return await GetByIdAsync(item.Id);
    }

    public async Task RemoveAsync(int userId, int bookId)
    {
        int deletedCount = await Database.WishlistItems
            .Where(item => item.UserId == userId && item.BookId == bookId)
            .ExecuteDeleteAsync();
        if (deletedCount == 0)
            throw new NotFoundException("Knjiga nije na vašoj listi želja.");
    }
}

public class NotificationService(BookBorrowDbContext database, IMapper mapper)
    : BaseService<NotificationResponse, NotificationSearchObject, Notification>(database, mapper), INotificationService
{
    protected override IQueryable<Notification> ApplyFilter(IQueryable<Notification> query, NotificationSearchObject search)
    {
        query = query.Where(notification => notification.UserId == search.UserId);
        if (search.IsRead != null)
            query = query.Where(notification => notification.IsRead == search.IsRead);

        return query;
    }

    public async Task MarkAsReadAsync(int userId, int notificationId)
    {
        int updatedCount = await Database.Notifications
            .Where(notification => notification.Id == notificationId && notification.UserId == userId)
            .ExecuteUpdateAsync(setters => setters.SetProperty(notification => notification.IsRead, true));
        if (updatedCount == 0)
            throw new NotFoundException("Notifikacija ne postoji.");
    }

    public Task MarkAllAsReadAsync(int userId) => Database.Notifications
        .Where(notification => notification.UserId == userId && !notification.IsRead)
        .ExecuteUpdateAsync(setters => setters.SetProperty(notification => notification.IsRead, true));
}
