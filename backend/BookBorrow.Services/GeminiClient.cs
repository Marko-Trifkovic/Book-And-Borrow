using System.Net.Http.Json;
using System.Text.Json;
using BookBorrow.Model.Enums;
using BookBorrow.Model.Exceptions;
using BookBorrow.Services.Database;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;

namespace BookBorrow.Services;

public interface IGeminiClient
{
    Task<string> AskAsync(string instructions, List<ChatMessage> messages);
}

public class GeminiClient(HttpClient httpClient, IConfiguration configuration, ILogger<GeminiClient> logger) : IGeminiClient
{
    private readonly string _model = configuration["Gemini:Model"] ?? "gemini-3.5-flash-lite";

    public async Task<string> AskAsync(string instructions, List<ChatMessage> messages)
    {
        object request = new
        {
            systemInstruction = new { parts = new[] { new { text = instructions } } },
            contents = messages.Select(message => new
            {
                role = message.Role == ChatMessageRole.User ? "user" : "model",
                parts = new[] { new { text = message.Content } },
            }),
        };

        try
        {
            using HttpResponseMessage response = await httpClient.PostAsJsonAsync($"v1beta/models/{_model}:generateContent", request);
            response.EnsureSuccessStatusCode();
            GeminiResponse? result = await response.Content.ReadFromJsonAsync<GeminiResponse>();
            string answer = string.Concat(result?.Candidates?.FirstOrDefault()?.Content?.Parts?.Select(part => part.Text) ?? []).Trim();
            if (answer != "")
                return answer;

            logger.LogWarning("Gemini je vratio prazan odgovor.");
        }
        catch (Exception exception) when (exception is HttpRequestException or TaskCanceledException or JsonException)
        {
            logger.LogError(exception, "Poziv Gemini API-ja nije uspio.");
        }

        throw new BusinessException("Asistent trenutno nije dostupan. Pokušajte ponovo.");
    }

    private class GeminiResponse
    {
        public List<GeminiCandidate>? Candidates { get; set; }
    }

    private class GeminiCandidate
    {
        public GeminiContent? Content { get; set; }
    }

    private class GeminiContent
    {
        public List<GeminiPart>? Parts { get; set; }
    }

    private class GeminiPart
    {
        public string? Text { get; set; }
    }
}
