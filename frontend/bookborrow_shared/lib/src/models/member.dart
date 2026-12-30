import 'package:json_annotation/json_annotation.dart';

import 'utc_date_time_converter.dart';

part 'member.g.dart';

@JsonSerializable(converters: [UtcDateTimeConverter()])
class News {
  final int id;
  final String title;
  final String body;
  final String? image;
  final DateTime publishedAt;
  final String authorName;

  News({
    required this.id,
    required this.title,
    required this.body,
    this.image,
    required this.publishedAt,
    required this.authorName,
  });

  factory News.fromJson(Map<String, dynamic> json) => _$NewsFromJson(json);
}

@JsonSerializable(converters: [UtcDateTimeConverter()])
class Review {
  final int id;
  final int userId;
  final String username;
  final int bookId;
  final String bookTitle;
  final int rating;
  final String? comment;
  final DateTime createdAt;

  Review({
    required this.id,
    required this.userId,
    required this.username,
    required this.bookId,
    required this.bookTitle,
    required this.rating,
    this.comment,
    required this.createdAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) => _$ReviewFromJson(json);
}

@JsonSerializable(converters: [UtcDateTimeConverter()])
class WishlistItem {
  final int id;
  final int bookId;
  final String bookTitle;
  final String authorName;
  final double? averageRating;
  final int availableCopies;
  final DateTime addedAt;

  WishlistItem({
    required this.id,
    required this.bookId,
    required this.bookTitle,
    required this.authorName,
    this.averageRating,
    required this.availableCopies,
    required this.addedAt,
  });

  factory WishlistItem.fromJson(Map<String, dynamic> json) => _$WishlistItemFromJson(json);
}

@JsonSerializable(converters: [UtcDateTimeConverter()])
class MemberNotification {
  final int id;
  final String title;
  final String body;
  final bool isRead;
  final DateTime createdAt;

  MemberNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.isRead,
    required this.createdAt,
  });

  factory MemberNotification.fromJson(Map<String, dynamic> json) => _$MemberNotificationFromJson(json);
}
