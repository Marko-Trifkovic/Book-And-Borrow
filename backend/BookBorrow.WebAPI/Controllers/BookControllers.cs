using BookBorrow.Model;
using BookBorrow.Model.Requests;
using BookBorrow.Model.Responses;
using BookBorrow.Model.SearchObjects;
using BookBorrow.Model.Validation;
using BookBorrow.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace BookBorrow.WebAPI.Controllers;

public class BooksController(IBookService service)
    : BaseCRUDController<BookResponse, BookSearchObject, BookInsertRequest, BookUpsertRequest>(service)
{
    [HttpGet("{id:int}/image")]
    public async Task<FileContentResult> GetImage(int id)
    {
        byte[] image = await service.GetImageAsync(id);

        return File(image, ImageFileAttribute.GetMimeType(image) ?? "application/octet-stream");
    }

    [HttpGet("isbn/{isbn}")]
    [Authorize(Roles = Roles.Admin)]
    public Task<IsbnLookupResponse> LookupIsbn(string isbn) => service.LookupIsbnAsync(isbn);
}

public class BookCopiesController(IBookCopyService service)
    : BaseCRUDController<BookCopyResponse, BookCopySearchObject, BookCopyInsertRequest, BookCopyUpdateRequest>(service);

public class NewsController(INewsService service)
    : BaseCRUDController<NewsResponse, BaseSearchObject, NewsInsertRequest, NewsUpdateRequest>(service)
{
    [HttpGet("{id:int}/image")]
    public async Task<FileContentResult> GetImage(int id)
    {
        byte[] image = await service.GetImageAsync(id);

        return File(image, ImageFileAttribute.GetMimeType(image) ?? "application/octet-stream");
    }

    public override Task<NewsResponse> Create(NewsInsertRequest request)
    {
        request.AuthorUserId = User.GetUserId();

        return base.Create(request);
    }
}
