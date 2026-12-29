using System.Text.RegularExpressions;
using BookBorrow.Model.Enums;
using BookBorrow.Model.Exceptions;
using BookBorrow.Model.Requests;
using BookBorrow.Model.Responses;
using BookBorrow.Model.SearchObjects;
using BookBorrow.Model.Validation;
using BookBorrow.Services.Database;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;

namespace BookBorrow.Services;

public class BookService(BookBorrowDbContext database, IMapper mapper, IOpenLibraryClient openLibraryClient)
    : BaseCRUDService<BookResponse, BookSearchObject, Book, BookInsertRequest, BookUpsertRequest>(database, mapper), IBookService
{
    private const string AccentInsensitive = "Latin1_General_CI_AI";

    public override async Task<PagedResult<BookResponse>> GetAsync(BookSearchObject search)
    {
        PagedResult<BookResponse> result = await base.GetAsync(search);
        foreach (BookResponse book in result.Items)
            book.CoverImage = null;

        return result;
    }

    public static string CreateInventoryCode(string title, int number)
    {
        string prefix = new string(title.Where(char.IsLetterOrDigit).Take(2).ToArray()).ToUpperInvariant();

        return $"{prefix}-{number:D3}";
    }

    public static string FormatAuthors(IEnumerable<Author> authors) =>
        string.Join(", ", authors.OrderBy(author => author.LastName).ThenBy(author => author.FirstName).Select(author => $"{author.FirstName} {author.LastName}"));

    public async Task<byte[]> GetImageAsync(int id) =>
        await Database.Books.Where(book => book.Id == id).Select(book => book.CoverImage).FirstOrDefaultAsync()
            ?? throw new NotFoundException("Knjiga nema naslovnu sliku.");

    public async Task<IsbnLookupResponse> LookupIsbnAsync(string isbn)
    {
        if (!Regex.IsMatch(isbn, IsbnFormat.Pattern))
            throw new BusinessException(IsbnFormat.Message);
        await EnsureIsbnIsFreeAsync(isbn, 0);

        OpenLibraryBook book = await openLibraryClient.FindByIsbnAsync(isbn)
            ?? throw new NotFoundException($"Open Library nema podatke za ISBN {isbn}. Unesite podatke ručno.");
        Match year = Regex.Match(book.PublishDate ?? "", @"\d{4}");
        List<int> authorIds = [];
        List<string> missingAuthorNames = [];
        foreach (string authorName in book.AuthorNames)
        {
            int? authorId = await Database.Authors
                .Where(author => EF.Functions.Collate(author.FirstName + " " + author.LastName, AccentInsensitive) == authorName)
                .Select(author => (int?)author.Id)
                .FirstOrDefaultAsync();
            if (authorId == null)
                missingAuthorNames.Add(authorName);
            else if (!authorIds.Contains(authorId.Value))
                authorIds.Add(authorId.Value);
        }
        bool isCoverValid = book.Cover != null
            && book.Cover.Length <= ImageFileAttribute.MaxSizeInBytes
            && ImageFileAttribute.GetMimeType(book.Cover) != null;

        return new IsbnLookupResponse
        {
            Isbn = isbn,
            Title = book.Title.Length > 200 ? book.Title[..200] : book.Title,
            AuthorIds = authorIds,
            MissingAuthorNames = missingAuthorNames,
            PublisherName = book.PublisherName,
            PublisherId = await Database.Publishers
                .Where(publisher => EF.Functions.Collate(publisher.Name, AccentInsensitive) == book.PublisherName)
                .Select(publisher => (int?)publisher.Id)
                .FirstOrDefaultAsync(),
            PublicationYear = year.Success ? int.Parse(year.Value) : null,
            CoverImage = isCoverValid ? book.Cover : null,
        };
    }

    protected override IQueryable<Book> AddIncludes(IQueryable<Book> query) => query
        .Include(book => book.Authors)
        .Include(book => book.Publisher)
        .Include(book => book.Category)
        .Include(book => book.Copies)
        .Include(book => book.Reviews);

    protected override IQueryable<Book> ApplyFilter(IQueryable<Book> query, BookSearchObject search)
    {
        if (!string.IsNullOrWhiteSpace(search.FTS))
        {
            query = query.Where(book => book.Title.Contains(search.FTS)
                || book.Authors.Any(author => (author.FirstName + " " + author.LastName).Contains(search.FTS))
                || book.Isbn == search.FTS);
        }
        if (search.AuthorId != null)
            query = query.Where(book => book.Authors.Any(author => author.Id == search.AuthorId));
        if (search.CategoryId != null)
            query = query.Where(book => book.CategoryId == search.CategoryId);
        if (search.PublisherId != null)
            query = query.Where(book => book.PublisherId == search.PublisherId);
        if (search.IsAvailable != null)
            query = query.Where(book => book.Copies.Any(copy => copy.Status == BookCopyStatus.Available) == search.IsAvailable);

        return query;
    }

    protected override BookResponse MapToResponse(Book book)
    {
        BookResponse response = base.MapToResponse(book);
        response.AuthorIds = book.Authors.Select(author => author.Id).ToList();
        response.AuthorName = FormatAuthors(book.Authors);
        response.ReviewCount = book.Reviews.Count;
        response.AverageRating = book.Reviews.Count == 0 ? null : Math.Round(book.Reviews.Average(review => review.Rating), 2);
        response.TotalCopies = book.Copies.Count(copy => copy.Status != BookCopyStatus.Lost);
        response.AvailableCopies = book.Copies.Count(copy => copy.Status == BookCopyStatus.Available);

        return response;
    }

    protected override async Task BeforeInsert(Book book, BookInsertRequest request)
    {
        book.Authors = await ValidateAsync(request, 0);
        if (request.CopyCount == 0)
            return;

        List<string> inventoryCodes = await Database.BookCopies.Select(copy => copy.InventoryCode).ToListAsync();
        int lastNumber = inventoryCodes
            .Select(code => int.TryParse(code[(code.LastIndexOf('-') + 1)..], out int number) ? number : 0)
            .DefaultIfEmpty()
            .Max();
        for (int copyNumber = 1; copyNumber <= request.CopyCount; copyNumber++)
            book.Copies.Add(new BookCopy { InventoryCode = CreateInventoryCode(book.Title, lastNumber + copyNumber), Status = BookCopyStatus.Available });
    }

    protected override async Task BeforeUpdate(Book book, BookUpsertRequest request)
    {
        List<Author> authors = await ValidateAsync(request, book.Id);
        await Database.Entry(book).Collection(entry => entry.Authors).LoadAsync();
        book.Authors.Clear();
        foreach (Author author in authors)
            book.Authors.Add(author);
    }

    protected override async Task BeforeDelete(Book book)
    {
        if (await Database.BookCopies.AnyAsync(copy => copy.BookId == book.Id)
            || await Database.Loans.AnyAsync(loan => loan.BookId == book.Id)
            || await Database.Reservations.AnyAsync(reservation => reservation.BookId == book.Id))
            throw new BusinessException($"Knjigu \"{book.Title}\" nije moguće obrisati jer ima primjerke, posudbe ili rezervacije.");

        await Database.WishlistItems.Where(item => item.BookId == book.Id).ExecuteDeleteAsync();
    }

    private async Task<List<Author>> ValidateAsync(BookUpsertRequest request, int bookId)
    {
        if (request.PublicationYear > DateTime.UtcNow.Year)
            throw new BusinessException("Godina izdanja ne može biti u budućnosti.");
        if (request.Isbn != null)
            await EnsureIsbnIsFreeAsync(request.Isbn, bookId);
        if (request.AuthorIds.Distinct().Count() != request.AuthorIds.Count)
            throw new BusinessException("Isti autor je odabran više puta.");
        await EnsureExistsAsync<Publisher>(request.PublisherId, "Odabrani izdavač ne postoji.");
        await EnsureExistsAsync<Category>(request.CategoryId, "Odabrana kategorija ne postoji.");

        List<Author> authors = await Database.Authors.Where(author => request.AuthorIds.Contains(author.Id)).ToListAsync();
        if (authors.Count != request.AuthorIds.Count)
            throw new BusinessException("Odabrani autor ne postoji.");

        return authors;
    }

    private async Task EnsureIsbnIsFreeAsync(string isbn, int bookId)
    {
        string? title = await Database.Books
            .Where(book => book.Isbn == isbn && book.Id != bookId)
            .Select(book => book.Title)
            .FirstOrDefaultAsync();
        if (title != null)
            throw new BusinessException($"Knjiga sa ISBN-om {isbn} već postoji u biblioteci: \"{title}\".");
    }
}

public class BookCopyService(BookBorrowDbContext database, IMapper mapper)
    : BaseCRUDService<BookCopyResponse, BookCopySearchObject, BookCopy, BookCopyInsertRequest, BookCopyUpdateRequest>(database, mapper), IBookCopyService
{
    protected override IQueryable<BookCopy> AddIncludes(IQueryable<BookCopy> query) => query.Include(copy => copy.Book);

    protected override IQueryable<BookCopy> ApplyFilter(IQueryable<BookCopy> query, BookCopySearchObject search)
    {
        if (!string.IsNullOrWhiteSpace(search.FTS))
            query = query.Where(copy => copy.InventoryCode.Contains(search.FTS));
        if (search.BookId != null)
            query = query.Where(copy => copy.BookId == search.BookId);
        if (search.Status != null)
            query = query.Where(copy => copy.Status == search.Status);

        return query;
    }

    protected override async Task BeforeInsert(BookCopy copy, BookCopyInsertRequest request)
    {
        await EnsureExistsAsync<Book>(request.BookId, "Odabrana knjiga ne postoji.");
        await EnsureInventoryCodeIsFreeAsync(request.InventoryCode, 0);
        copy.Status = BookCopyStatus.Available;
    }

    protected override async Task BeforeUpdate(BookCopy copy, BookCopyUpdateRequest request)
    {
        await EnsureInventoryCodeIsFreeAsync(request.InventoryCode, copy.Id);

        BookCopyStatus currentStatus = Database.Entry(copy).Property(entry => entry.Status).OriginalValue;
        if (request.Status == currentStatus)
            return;
        if (request.Status is not (BookCopyStatus.Available or BookCopyStatus.Lost))
            throw new BusinessException("Status primjerka se ručno može postaviti samo na Available ili Lost; ostale statuse mijenjaju posudbe i rezervacije.");
        if (currentStatus is BookCopyStatus.Borrowed or BookCopyStatus.Reserved)
            throw new BusinessException("Primjerak je trenutno posuđen ili rezervisan, pa mu se status ne može ručno mijenjati.");
    }

    protected override async Task BeforeDelete(BookCopy copy)
    {
        if (await Database.Loans.AnyAsync(loan => loan.BookCopyId == copy.Id)
            || await Database.Reservations.AnyAsync(reservation => reservation.BookCopyId == copy.Id))
            throw new BusinessException($"Primjerak {copy.InventoryCode} ima istoriju posudbi i ne može se obrisati. Označite ga kao izgubljen (Lost).");
    }

    private async Task EnsureInventoryCodeIsFreeAsync(string inventoryCode, int copyId)
    {
        if (await Database.BookCopies.AnyAsync(copy => copy.InventoryCode == inventoryCode && copy.Id != copyId))
            throw new BusinessException($"Inventarni broj {inventoryCode} je već zauzet.");
    }
}
