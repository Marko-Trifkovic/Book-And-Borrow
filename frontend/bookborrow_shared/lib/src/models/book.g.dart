// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'book.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Book _$BookFromJson(Map<String, dynamic> json) => Book(
  id: (json['id'] as num).toInt(),
  title: json['title'] as String,
  isbn: json['isbn'] as String?,
  authorIds: (json['authorIds'] as List<dynamic>)
      .map((e) => (e as num).toInt())
      .toList(),
  authorName: json['authorName'] as String,
  publisherId: (json['publisherId'] as num).toInt(),
  publisherName: json['publisherName'] as String,
  categoryId: (json['categoryId'] as num).toInt(),
  categoryName: json['categoryName'] as String,
  publicationYear: (json['publicationYear'] as num).toInt(),
  description: json['description'] as String?,
  coverImage: json['coverImage'] as String?,
  averageRating: (json['averageRating'] as num?)?.toDouble(),
  reviewCount: (json['reviewCount'] as num).toInt(),
  totalCopies: (json['totalCopies'] as num).toInt(),
  availableCopies: (json['availableCopies'] as num).toInt(),
);

IsbnLookup _$IsbnLookupFromJson(Map<String, dynamic> json) => IsbnLookup(
  isbn: json['isbn'] as String,
  title: json['title'] as String,
  authorIds: (json['authorIds'] as List<dynamic>)
      .map((e) => (e as num).toInt())
      .toList(),
  missingAuthorNames: (json['missingAuthorNames'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  publisherName: json['publisherName'] as String?,
  publisherId: (json['publisherId'] as num?)?.toInt(),
  publicationYear: (json['publicationYear'] as num?)?.toInt(),
  coverImage: json['coverImage'] as String?,
);

BookCopy _$BookCopyFromJson(Map<String, dynamic> json) => BookCopy(
  id: (json['id'] as num).toInt(),
  bookId: (json['bookId'] as num).toInt(),
  bookTitle: json['bookTitle'] as String,
  inventoryCode: json['inventoryCode'] as String,
  status: $enumDecode(_$BookCopyStatusEnumMap, json['status']),
);

const _$BookCopyStatusEnumMap = {
  BookCopyStatus.available: 'Available',
  BookCopyStatus.reserved: 'Reserved',
  BookCopyStatus.borrowed: 'Borrowed',
  BookCopyStatus.lost: 'Lost',
};
