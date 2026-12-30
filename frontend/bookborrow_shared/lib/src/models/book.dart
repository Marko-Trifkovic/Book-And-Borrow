import 'package:json_annotation/json_annotation.dart';

part 'book.g.dart';

@JsonEnum(fieldRename: FieldRename.pascal)
enum BookCopyStatus {
  available('Slobodan'),
  reserved('Rezervisan'),
  borrowed('Posuđen'),
  lost('Izgubljen');

  const BookCopyStatus(this.label);

  final String label;
}

@JsonSerializable()
class Book {
  final int id;
  final String title;
  final String? isbn;
  final List<int> authorIds;
  final String authorName;
  final int publisherId;
  final String publisherName;
  final int categoryId;
  final String categoryName;
  final int publicationYear;
  final String? description;
  final String? coverImage;
  final double? averageRating;
  final int reviewCount;
  final int totalCopies;
  final int availableCopies;

  Book({
    required this.id,
    required this.title,
    this.isbn,
    required this.authorIds,
    required this.authorName,
    required this.publisherId,
    required this.publisherName,
    required this.categoryId,
    required this.categoryName,
    required this.publicationYear,
    this.description,
    this.coverImage,
    this.averageRating,
    required this.reviewCount,
    required this.totalCopies,
    required this.availableCopies,
  });

  factory Book.fromJson(Map<String, dynamic> json) => _$BookFromJson(json);
}

@JsonSerializable()
class IsbnLookup {
  final String isbn;
  final String title;
  final List<int> authorIds;
  final List<String> missingAuthorNames;
  final String? publisherName;
  final int? publisherId;
  final int? publicationYear;
  final String? coverImage;

  IsbnLookup({
    required this.isbn,
    required this.title,
    required this.authorIds,
    required this.missingAuthorNames,
    this.publisherName,
    this.publisherId,
    this.publicationYear,
    this.coverImage,
  });

  factory IsbnLookup.fromJson(Map<String, dynamic> json) => _$IsbnLookupFromJson(json);
}

@JsonSerializable()
class BookCopy {
  final int id;
  final int bookId;
  final String bookTitle;
  final String inventoryCode;
  final BookCopyStatus status;

  BookCopy({
    required this.id,
    required this.bookId,
    required this.bookTitle,
    required this.inventoryCode,
    required this.status,
  });

  factory BookCopy.fromJson(Map<String, dynamic> json) => _$BookCopyFromJson(json);
}
