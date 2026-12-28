using BookBorrow.Model.Messages;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata;

namespace BookBorrow.Services.Database;

public class BookBorrowDbContext(DbContextOptions<BookBorrowDbContext> options) : DbContext(options)
{
    public DbSet<Country> Countries => Set<Country>();
    public DbSet<City> Cities => Set<City>();
    public DbSet<Category> Categories => Set<Category>();
    public DbSet<Author> Authors => Set<Author>();
    public DbSet<Publisher> Publishers => Set<Publisher>();
    public DbSet<Role> Roles => Set<Role>();
    public DbSet<UserRole> UserRoles => Set<UserRole>();

    public DbSet<User> Users => Set<User>();
    public DbSet<Book> Books => Set<Book>();
    public DbSet<BookCopy> BookCopies => Set<BookCopy>();
    public DbSet<Loan> Loans => Set<Loan>();
    public DbSet<LoanStatusHistory> LoanStatusHistory => Set<LoanStatusHistory>();
    public DbSet<Fine> Fines => Set<Fine>();
    public DbSet<Reservation> Reservations => Set<Reservation>();
    public DbSet<Review> Reviews => Set<Review>();
    public DbSet<WishlistItem> WishlistItems => Set<WishlistItem>();
    public DbSet<Notification> Notifications => Set<Notification>();
    public DbSet<News> News => Set<News>();
    public DbSet<ChatSession> ChatSessions => Set<ChatSession>();
    public DbSet<ChatMessage> ChatMessages => Set<ChatMessage>();
    public DbSet<RevokedToken> RevokedTokens => Set<RevokedToken>();
    public DbSet<PasswordResetToken> PasswordResetTokens => Set<PasswordResetToken>();

    public Task LockBookAsync(int bookId) =>
        Database.ExecuteSqlAsync($"SELECT Id FROM Books WITH (UPDLOCK, HOLDLOCK) WHERE Id = {bookId}");

    public Task<decimal> GetUnpaidFinesAsync(int userId) =>
        Fines.Where(fine => fine.Loan.UserId == userId && fine.PaidAt == null).SumAsync(fine => fine.Amount);

    public EmailMessage AddNotification(User user, string title, string body)
    {
        Notifications.Add(new Notification { UserId = user.Id, Title = title, Body = body, CreatedAt = DateTime.UtcNow });

        return new EmailMessage { To = user.Email, Subject = title, Body = body };
    }

    protected override void ConfigureConventions(ModelConfigurationBuilder configurationBuilder)
    {
        configurationBuilder.Properties<Enum>().HaveConversion<string>().HaveMaxLength(20);
    }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        foreach (IMutableForeignKey? foreignKey in modelBuilder.Model.GetEntityTypes().SelectMany(entityType => entityType.GetForeignKeys()))
        {
            foreignKey.DeleteBehavior = DeleteBehavior.Restrict;
        }

        modelBuilder.Entity<ChatMessage>()
            .HasOne(chatMessage => chatMessage.ChatSession)
            .WithMany(chatSession => chatSession.Messages)
            .OnDelete(DeleteBehavior.Cascade);

        modelBuilder.Entity<Book>().HasMany(book => book.Authors).WithMany().UsingEntity(join => join.ToTable("BookAuthors"));

        modelBuilder.Entity<UserRole>().HasKey(userRole => new { userRole.UserId, userRole.RoleId });

        modelBuilder.Entity<Country>().HasIndex(country => country.Name).IsUnique();
        modelBuilder.Entity<Category>().HasIndex(category => category.Name).IsUnique();
        modelBuilder.Entity<Publisher>().HasIndex(publisher => publisher.Name).IsUnique();
        modelBuilder.Entity<Role>().HasIndex(role => role.Name).IsUnique();
        modelBuilder.Entity<User>().HasIndex(user => user.Username).IsUnique();
        modelBuilder.Entity<User>().HasIndex(user => user.Email).IsUnique();
        modelBuilder.Entity<BookCopy>().HasIndex(bookCopy => bookCopy.InventoryCode).IsUnique();
        modelBuilder.Entity<Book>().HasIndex(book => book.Isbn).IsUnique();
        modelBuilder.Entity<Review>().HasIndex(review => new { review.UserId, review.BookId }).IsUnique();
        modelBuilder.Entity<WishlistItem>().HasIndex(wishlistItem => new { wishlistItem.UserId, wishlistItem.BookId }).IsUnique();
        modelBuilder.Entity<Fine>().HasOne(fine => fine.Loan).WithOne(loan => loan.Fine).HasForeignKey<Fine>(fine => fine.LoanId).OnDelete(DeleteBehavior.Restrict);
        modelBuilder.Entity<RevokedToken>().HasIndex(revokedToken => revokedToken.Jti).IsUnique();

        modelBuilder.Entity<Review>().ToTable(table => table.HasCheckConstraint("CK_Reviews_Rating", "[Rating] BETWEEN 1 AND 5"));
    }
}
