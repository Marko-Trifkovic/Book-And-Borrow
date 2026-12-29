using BookBorrow.Model.Exceptions;
using BookBorrow.Model.Requests;
using BookBorrow.Model.Responses;
using BookBorrow.Model.SearchObjects;
using BookBorrow.Services.Database;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;

namespace BookBorrow.Services;

public class NewsService(BookBorrowDbContext database, IMapper mapper)
    : BaseCRUDService<NewsResponse, BaseSearchObject, News, NewsInsertRequest, NewsUpdateRequest>(database, mapper), INewsService
{
    public override async Task<PagedResult<NewsResponse>> GetAsync(BaseSearchObject search)
    {
        PagedResult<NewsResponse> result = await base.GetAsync(search);
        foreach (NewsResponse news in result.Items)
            news.Image = null;

        return result;
    }

    public async Task<byte[]> GetImageAsync(int id) =>
        await Database.News.Where(news => news.Id == id).Select(news => news.Image).FirstOrDefaultAsync()
            ?? throw new NotFoundException("Obavijest nema sliku.");

    protected override IQueryable<News> AddIncludes(IQueryable<News> query) => query.Include(news => news.AuthorUser);

    protected override IQueryable<News> ApplyFilter(IQueryable<News> query, BaseSearchObject search)
    {
        if (!string.IsNullOrWhiteSpace(search.FTS))
            query = query.Where(news => news.Title.Contains(search.FTS) || news.Body.Contains(search.FTS));

        return query;
    }

    protected override NewsResponse MapToResponse(News news)
    {
        NewsResponse response = base.MapToResponse(news);
        response.AuthorName = $"{news.AuthorUser.FirstName} {news.AuthorUser.LastName}";

        return response;
    }

    protected override Task BeforeInsert(News news, NewsInsertRequest request)
    {
        news.PublishedAt = DateTime.UtcNow;

        return Task.CompletedTask;
    }
}
