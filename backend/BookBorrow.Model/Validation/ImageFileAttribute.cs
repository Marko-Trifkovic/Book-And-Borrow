using System.ComponentModel.DataAnnotations;

namespace BookBorrow.Model.Validation;

public class ImageFileAttribute : ValidationAttribute
{
    public const int MaxSizeInBytes = 2 * 1024 * 1024;
    private static readonly byte[] JpegSignature = [0xFF, 0xD8, 0xFF];
    private static readonly byte[] PngSignature = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];

    public static string? GetMimeType(byte[] content)
    {
        if (content.AsSpan().StartsWith(JpegSignature))
            return "image/jpeg";
        if (content.AsSpan().StartsWith(PngSignature))
            return "image/png";

        return null;
    }

    protected override ValidationResult? IsValid(object? value, ValidationContext validationContext)
    {
        if (value is not byte[] content)
            return ValidationResult.Success;
        if (content.Length > MaxSizeInBytes)
            return new ValidationResult("Slika može imati najviše 2 MB.", [validationContext.MemberName!]);
        if (GetMimeType(content) == null)
            return new ValidationResult("Slika mora biti u JPEG ili PNG formatu.", [validationContext.MemberName!]);

        return ValidationResult.Success;
    }
}
