using BookBorrow.Model.Requests;
using BookBorrow.Model.Responses;
using BookBorrow.Model.SearchObjects;
using BookBorrow.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace BookBorrow.WebAPI.Controllers;

public class CountriesController(ICountryService service)
    : BaseCRUDController<CountryResponse, BaseSearchObject, CountryUpsertRequest, CountryUpsertRequest>(service);

public class CitiesController(ICityService service)
    : BaseCRUDController<CityResponse, CitySearchObject, CityUpsertRequest, CityUpsertRequest>(service)
{
    [HttpGet]
    [AllowAnonymous]
    public override Task<PagedResult<CityResponse>> Get([FromQuery] CitySearchObject search) => base.Get(search);
}

public class AuthorsController(IAuthorService service)
    : BaseCRUDController<AuthorResponse, BaseSearchObject, AuthorUpsertRequest, AuthorUpsertRequest>(service);

public class PublishersController(IPublisherService service)
    : BaseCRUDController<PublisherResponse, BaseSearchObject, PublisherUpsertRequest, PublisherUpsertRequest>(service);
