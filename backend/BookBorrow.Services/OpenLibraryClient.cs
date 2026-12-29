using System.Net.Http.Json;
using System.Text.Json;
using System.Text.Json.Serialization;
using BookBorrow.Model.Exceptions;
using Microsoft.Extensions.Logging;

namespace BookBorrow.Services;

public record OpenLibraryBook(string Title, List<string> AuthorNames, string? PublisherName, string? PublishDate, byte[]? Cover);

public interface IOpenLibraryClient
{
    Task<OpenLibraryBook?> FindByIsbnAsync(string isbn);
}

public class OpenLibraryClient(HttpClient httpClient, ILogger<OpenLibraryClient> logger) : IOpenLibraryClient
{
    public async Task<OpenLibraryBook?> FindByIsbnAsync(string isbn)
    {
        Dictionary<string, OpenLibraryData>? result;
        try
        {
            result = await httpClient.GetFromJsonAsync<Dictionary<string, OpenLibraryData>>($"api/books?bibkeys=ISBN:{isbn}&format=json&jscmd=data");
        }
        catch (Exception exception) when (exception is HttpRequestException or TaskCanceledException or JsonException)
        {
            logger.LogError(exception, "Poziv Open Library API-ja nije uspio.");
            throw new BusinessException("Open Library trenutno nije dostupan. Pokušajte ponovo ili unesite podatke ručno.");
        }

        if (result == null || !result.TryGetValue($"ISBN:{isbn}", out OpenLibraryData? data) || string.IsNullOrWhiteSpace(data.Title))
            return null;

        byte[]? cover = data.Cover?.Large == null ? null : await DownloadCoverAsync(data.Cover.Large);

        return new OpenLibraryBook(
            data.Title.Trim(),
            (data.Authors ?? []).Select(author => author.Name?.Trim()).OfType<string>().Where(name => name != "").Distinct().ToList(),
            data.Publishers?.FirstOrDefault()?.Name?.Trim(),
            data.PublishDate,
            cover);
    }

    private async Task<byte[]?> DownloadCoverAsync(string url)
    {
        try
        {
            return await httpClient.GetByteArrayAsync(url);
        }
        catch (Exception exception) when (exception is HttpRequestException or TaskCanceledException)
        {
            logger.LogWarning(exception, "Korica sa Open Library nije preuzeta.");

            return null;
        }
    }

    private class OpenLibraryData
    {
        public string? Title { get; set; }
        public List<OpenLibraryName>? Authors { get; set; }
        public List<OpenLibraryName>? Publishers { get; set; }

        [JsonPropertyName("publish_date")]
        public string? PublishDate { get; set; }

        public OpenLibraryCover? Cover { get; set; }
    }

    private class OpenLibraryName
    {
        public string? Name { get; set; }
    }

    private class OpenLibraryCover
    {
        public string? Large { get; set; }
    }
}
