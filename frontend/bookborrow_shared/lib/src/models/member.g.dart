// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

News _$NewsFromJson(Map<String, dynamic> json) => News(
  id: (json['id'] as num).toInt(),
  title: json['title'] as String,
  body: json['body'] as String,
  image: json['image'] as String?,
  publishedAt: const UtcDateTimeConverter().fromJson(
    json['publishedAt'] as String,
  ),
  authorName: json['authorName'] as String,
);

Review _$ReviewFromJson(Map<String, dynamic> json) => Review(
  id: (json['id'] as num).toInt(),
  userId: (json['userId'] as num).toInt(),
  username: json['username'] as String,
  bookId: (json['bookId'] as num).toInt(),
  bookTitle: json['bookTitle'] as String,
  rating: (json['rating'] as num).toInt(),
  comment: json['comment'] as String?,
  createdAt: const UtcDateTimeConverter().fromJson(json['createdAt'] as String),
);

WishlistItem _$WishlistItemFromJson(Map<String, dynamic> json) => WishlistItem(
  id: (json['id'] as num).toInt(),
  bookId: (json['bookId'] as num).toInt(),
  bookTitle: json['bookTitle'] as String,
  authorName: json['authorName'] as String,
  averageRating: (json['averageRating'] as num?)?.toDouble(),
  availableCopies: (json['availableCopies'] as num).toInt(),
  addedAt: const UtcDateTimeConverter().fromJson(json['addedAt'] as String),
);

MemberNotification _$MemberNotificationFromJson(Map<String, dynamic> json) =>
    MemberNotification(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      body: json['body'] as String,
      isRead: json['isRead'] as bool,
      createdAt: const UtcDateTimeConverter().fromJson(
        json['createdAt'] as String,
      ),
    );
