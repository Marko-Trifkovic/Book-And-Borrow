using BookBorrow.Model.Enums;
using BookBorrow.Model.Exceptions;
using BookBorrow.Model.Responses;
using BookBorrow.Model.SearchObjects;
using BookBorrow.Services.Database;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;

namespace BookBorrow.Services;

public class ChatService(BookBorrowDbContext database, IMapper mapper, IGeminiClient geminiClient)
    : BaseService<ChatSessionResponse, ChatSessionSearchObject, ChatSession>(database, mapper), IChatService
{
    private const int MaxSessionsPerUser = 5;
    private const int MaxMessagesPerSession = 20;
    private const int MaxCatalogBooks = 300;
    private const int MaxTitleLength = 50;
    private const int MaxAnswerLength = 8000;

    private const string Instructions = """
        Ti si asistent biblioteke Book & Borrow. Pomažeš članovima da pronađu knjigu, provjere dostupnost i dobiju preporuku.
        Odgovaraj kratko, na bosanskom jeziku, običnim tekstom bez markdown oznaka.
        Preporučuj i spominji kao dostupne samo knjige iz kataloga ispod. Ako tražene knjige nema u katalogu, reci da je biblioteka nema.
        Uz svaku preporuku u jednoj rečenici objasni zašto odgovara onome što je član napisao.
        Ako knjiga nema slobodnih primjeraka, reci da se može rezervisati.
        Ako pitanje nije o knjigama ili biblioteci, ljubazno reci da pomažeš samo oko knjiga.
        Ne možeš sam poslati zahtjev za posudbu ni rezervaciju; član to radi na detaljima knjige.

        Trenutni katalog (naslov | autor | kategorija | godina | prosječna ocjena | slobodnih primjeraka):
        """;

    protected override IQueryable<ChatSession> AddIncludes(IQueryable<ChatSession> query) => query.Include(session => session.Messages);

    protected override IQueryable<ChatSession> ApplyFilter(IQueryable<ChatSession> query, ChatSessionSearchObject search) =>
        query.Where(session => session.UserId == search.UserId);

    protected override ChatSessionResponse MapToResponse(ChatSession session)
    {
        ChatSessionResponse response = base.MapToResponse(session);
        response.MessageCount = session.Messages.Count;
        response.LastMessage = session.Messages.OrderBy(message => message.Id).LastOrDefault()?.Content;

        return response;
    }

    public async Task<ChatSessionResponse> CreateAsync(int userId)
    {
        if (await Database.ChatSessions.CountAsync(session => session.UserId == userId) >= MaxSessionsPerUser)
            throw new BusinessException($"Možete imati najviše {MaxSessionsPerUser} razgovora. Obrišite neki postojeći.");

        ChatSession session = new ChatSession { UserId = userId, Title = "Novi razgovor", CreatedAt = DateTime.UtcNow };
        Database.ChatSessions.Add(session);
        await Database.SaveChangesAsync();

        return await GetByIdAsync(session.Id);
    }

    public async Task<List<ChatMessageResponse>> GetMessagesAsync(int userId, int sessionId)
    {
        ChatSession session = await LoadSessionAsync(userId, sessionId);

        return session.Messages.OrderBy(message => message.Id).Select(message => Mapper.Map<ChatMessageResponse>(message)).ToList();
    }

    public async Task<ChatMessageResponse> SendMessageAsync(int userId, int sessionId, string content)
    {
        ChatSession session = await LoadSessionAsync(userId, sessionId);
        if (session.Messages.Count + 2 > MaxMessagesPerSession)
            throw new BusinessException($"Razgovor može imati najviše {MaxMessagesPerSession} poruka. Započnite novi razgovor.");

        ChatMessage question = new ChatMessage { Role = ChatMessageRole.User, Content = content, CreatedAt = DateTime.UtcNow };
        List<ChatMessage> conversation = [.. session.Messages.OrderBy(message => message.Id), question];
        string answer = await geminiClient.AskAsync(Instructions + "\n" + await DescribeCatalogAsync(), conversation);
        if (answer.Length > MaxAnswerLength)
            answer = answer[..MaxAnswerLength];

        if (session.Messages.Count == 0)
            session.Title = content.Length > MaxTitleLength ? content[..MaxTitleLength] : content;

        ChatMessage reply = new ChatMessage { Role = ChatMessageRole.Assistant, Content = answer, CreatedAt = DateTime.UtcNow };
        session.Messages.Add(question);
        session.Messages.Add(reply);
        await Database.SaveChangesAsync();

        return Mapper.Map<ChatMessageResponse>(reply);
    }

    public async Task DeleteAsync(int userId, int sessionId)
    {
        Database.ChatSessions.Remove(await LoadSessionAsync(userId, sessionId));
        await Database.SaveChangesAsync();
    }

    private async Task<ChatSession> LoadSessionAsync(int userId, int sessionId) =>
        await Database.ChatSessions
            .Include(session => session.Messages)
            .FirstOrDefaultAsync(session => session.Id == sessionId && session.UserId == userId)
            ?? throw new NotFoundException("Razgovor ne postoji.");

    private async Task<string> DescribeCatalogAsync()
    {
        List<CatalogBook> books = await Database.Books
            .OrderBy(book => book.Title)
            .Take(MaxCatalogBooks)
            .Select(book => new CatalogBook
            {
                Title = book.Title,
                Authors = book.Authors.ToList(),
                Details = book.Category.Name
                    + " | " + book.PublicationYear
                    + " | " + (book.Reviews.Any() ? book.Reviews.Average(review => (double)review.Rating).ToString() : "nema ocjena")
                    + " | " + book.Copies.Count(copy => copy.Status == BookCopyStatus.Available),
            })
            .ToListAsync();

        return string.Join("\n", books.Select(book => $"{book.Title} | {BookService.FormatAuthors(book.Authors)} | {book.Details}"));
    }

    private class CatalogBook
    {
        public string Title { get; init; } = null!;
        public List<Author> Authors { get; init; } = [];
        public string Details { get; init; } = null!;
    }
}
