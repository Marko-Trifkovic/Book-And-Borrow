using System.Security.Claims;
using System.Text;
using System.Text.Json.Serialization;
using BookBorrow.Services;
using BookBorrow.Services.Database;
using BookBorrow.WebAPI;
using BookBorrow.WebAPI.Filters;
using EasyNetQ;
using Mapster;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.JsonWebTokens;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi;

DotNetEnv.Env.TraversePath().Load();
QuestPDF.Settings.License = QuestPDF.Infrastructure.LicenseType.Community;

WebApplicationBuilder builder = WebApplication.CreateBuilder(args);

string connectionString = builder.Configuration.GetConnectionString("Default")
    ?? throw new InvalidOperationException("ConnectionStrings__Default nije postavljen u .env");
string jwtKey = builder.Configuration["Jwt:Key"]
    ?? throw new InvalidOperationException("Jwt__Key nije postavljen u .env");
decimal fineDailyAmount = builder.Configuration.GetValue<decimal?>("Fines:DailyAmount")
    ?? throw new InvalidOperationException("Fines__DailyAmount nije postavljen u .env");

builder.Services.AddDbContext<BookBorrowDbContext>(options => options.UseSqlServer(connectionString));
builder.Services.AddMapster();
builder.Services.AddEasyNetQ($"host={builder.Configuration["RABBITMQ_HOST"] ?? "localhost"};username={builder.Configuration["RABBITMQ_USER"]};password={builder.Configuration["RABBITMQ_PASSWORD"]}")
    .UseSystemTextJson();
builder.Services.AddScoped<IEmailPublisher, EmailPublisher>();
builder.Services.AddSingleton(new FineSettings(fineDailyAmount));
builder.Services.AddHostedService<ReservationExpiryService>();

builder.Services.AddScoped<IAuthService, AuthService>();
builder.Services.AddScoped<IUserService, UserService>();
builder.Services.AddScoped<ICountryService, CountryService>();
builder.Services.AddScoped<ICityService, CityService>();
builder.Services.AddScoped<ICategoryService, CategoryService>();
builder.Services.AddScoped<IAuthorService, AuthorService>();
builder.Services.AddScoped<IPublisherService, PublisherService>();
builder.Services.AddScoped<IBookService, BookService>();
builder.Services.AddScoped<IBookCopyService, BookCopyService>();
builder.Services.AddScoped<INewsService, NewsService>();
builder.Services.AddScoped<IReviewService, ReviewService>();
builder.Services.AddScoped<IWishlistService, WishlistService>();
builder.Services.AddScoped<INotificationService, NotificationService>();
builder.Services.AddScoped<IReservationService, ReservationService>();
builder.Services.AddScoped<ILoanService, LoanService>();
builder.Services.AddScoped<IFineService, FineService>();
builder.Services.AddScoped<IReportService, ReportService>();
builder.Services.AddScoped<IChatService, ChatService>();
builder.Services.AddHttpClient<IGeminiClient, GeminiClient>(client =>
{
    client.BaseAddress = new Uri("https://generativelanguage.googleapis.com/");
    client.Timeout = TimeSpan.FromSeconds(30);
    client.DefaultRequestHeaders.Add("x-goog-api-key", builder.Configuration["Gemini:ApiKey"]);
});

builder.Services.AddHttpClient<IOpenLibraryClient, OpenLibraryClient>(client =>
{
    client.BaseAddress = new Uri("https://openlibrary.org/");
    client.Timeout = TimeSpan.FromSeconds(20);
    client.DefaultRequestHeaders.UserAgent.ParseAdd("BookBorrow/1.0");
});

builder.Services
    .AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidIssuer = builder.Configuration["Jwt:Issuer"],
            ValidateAudience = true,
            ValidAudience = builder.Configuration["Jwt:Audience"],
            ValidateLifetime = true,
            ValidateIssuerSigningKey = true,
            IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtKey)),
        };
        options.Events = new JwtBearerEvents
        {
            OnTokenValidated = async context =>
            {
                string? jti = context.Principal?.FindFirstValue(JwtRegisteredClaimNames.Jti);
                IAuthService authService = context.HttpContext.RequestServices.GetRequiredService<IAuthService>();
                if (!int.TryParse(context.Principal?.FindFirstValue(ClaimTypes.NameIdentifier), out int userId)
                    || jti == null
                    || !await authService.IsTokenValidAsync(userId, jti))
                    context.Fail("Token nije važeći.");
            },
        };
    });
builder.Services.AddAuthorization();

builder.Services.AddControllers(options => options.Filters.Add<ExceptionFilter>())
    .AddJsonOptions(options => options.JsonSerializerOptions.Converters.Add(new JsonStringEnumConverter()));
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(options =>
{
    options.AddSecurityDefinition("Bearer", new OpenApiSecurityScheme
    {
        Type = SecuritySchemeType.Http,
        Scheme = "bearer",
        BearerFormat = "JWT",
        Description = "Unesi JWT token dobijen pri loginu.",
    });
    options.AddSecurityRequirement(document => new OpenApiSecurityRequirement
    {
        [new OpenApiSecuritySchemeReference("Bearer", document)] = [],
    });
});

WebApplication app = builder.Build();

using (IServiceScope startupScope = app.Services.CreateScope())
{
    BookBorrowDbContext database = startupScope.ServiceProvider.GetRequiredService<BookBorrowDbContext>();
    await database.Database.MigrateAsync();
    await DatabaseSeeder.SeedAsync(database, fineDailyAmount);
}

app.UseSwagger();
app.UseSwaggerUI();

app.UseAuthentication();
app.UseAuthorization();
app.MapControllers();

app.Run();
