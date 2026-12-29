using BookBorrow.Model.Exceptions;
using BookBorrow.Model.Requests;
using BookBorrow.Model.Responses;
using BookBorrow.Model.SearchObjects;
using BookBorrow.Services.Database;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;

namespace BookBorrow.Services;

public class CountryService(BookBorrowDbContext database, IMapper mapper)
    : BaseCRUDService<CountryResponse, BaseSearchObject, Country, CountryUpsertRequest, CountryUpsertRequest>(database, mapper), ICountryService
{
    protected override IQueryable<Country> ApplyFilter(IQueryable<Country> query, BaseSearchObject search)
    {
        if (!string.IsNullOrWhiteSpace(search.FTS))
            query = query.Where(country => country.Name.Contains(search.FTS));

        return query;
    }

    protected override async Task BeforeDelete(Country country)
    {
        int cityCount = await Database.Cities.CountAsync(city => city.CountryId == country.Id);
        if (cityCount > 0)
            throw new BusinessException($"Državu \"{country.Name}\" nije moguće obrisati jer ima {cityCount} gradova.");
    }
}

public class CityService(BookBorrowDbContext database, IMapper mapper)
    : BaseCRUDService<CityResponse, CitySearchObject, City, CityUpsertRequest, CityUpsertRequest>(database, mapper), ICityService
{
    protected override IQueryable<City> AddIncludes(IQueryable<City> query) => query.Include(city => city.Country);

    protected override IQueryable<City> ApplyFilter(IQueryable<City> query, CitySearchObject search)
    {
        if (!string.IsNullOrWhiteSpace(search.FTS))
            query = query.Where(city => city.Name.Contains(search.FTS));
        if (search.CountryId != null)
            query = query.Where(city => city.CountryId == search.CountryId);

        return query;
    }

    protected override Task BeforeInsert(City city, CityUpsertRequest request) => EnsureExistsAsync<Country>(request.CountryId, "Odabrana država ne postoji.");

    protected override Task BeforeUpdate(City city, CityUpsertRequest request) => EnsureExistsAsync<Country>(request.CountryId, "Odabrana država ne postoji.");

    protected override async Task BeforeDelete(City city)
    {
        int userCount = await Database.Users.CountAsync(user => user.CityId == city.Id);
        if (userCount > 0)
            throw new BusinessException($"Grad \"{city.Name}\" nije moguće obrisati jer ga koristi {userCount} korisnika.");
    }
}

public class AuthorService(BookBorrowDbContext database, IMapper mapper)
    : BaseCRUDService<AuthorResponse, BaseSearchObject, Author, AuthorUpsertRequest, AuthorUpsertRequest>(database, mapper), IAuthorService
{
    protected override IQueryable<Author> ApplyFilter(IQueryable<Author> query, BaseSearchObject search)
    {
        if (!string.IsNullOrWhiteSpace(search.FTS))
            query = query.Where(author => (author.FirstName + " " + author.LastName).Contains(search.FTS));

        return query;
    }

    protected override async Task BeforeDelete(Author author)
    {
        int bookCount = await Database.Books.CountAsync(book => book.Authors.Any(bookAuthor => bookAuthor.Id == author.Id));
        if (bookCount > 0)
            throw new BusinessException($"Autora \"{author.FirstName} {author.LastName}\" nije moguće obrisati jer ima {bookCount} knjiga u fondu.");
    }
}

public class PublisherService(BookBorrowDbContext database, IMapper mapper)
    : BaseCRUDService<PublisherResponse, BaseSearchObject, Publisher, PublisherUpsertRequest, PublisherUpsertRequest>(database, mapper), IPublisherService
{
    protected override IQueryable<Publisher> ApplyFilter(IQueryable<Publisher> query, BaseSearchObject search)
    {
        if (!string.IsNullOrWhiteSpace(search.FTS))
            query = query.Where(publisher => publisher.Name.Contains(search.FTS));

        return query;
    }

    protected override async Task BeforeDelete(Publisher publisher)
    {
        int bookCount = await Database.Books.CountAsync(book => book.PublisherId == publisher.Id);
        if (bookCount > 0)
            throw new BusinessException($"Izdavača \"{publisher.Name}\" nije moguće obrisati jer ima {bookCount} knjiga u fondu.");
    }
}
