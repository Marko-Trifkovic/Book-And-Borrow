import 'package:json_annotation/json_annotation.dart';

import 'utc_date_time_converter.dart';

part 'chat.g.dart';

@JsonEnum(fieldRename: FieldRename.pascal)
enum ChatMessageRole { user, assistant }

@JsonSerializable(converters: [UtcDateTimeConverter()])
class ChatSession {
  final int id;
  final String title;
  final DateTime createdAt;
  final int messageCount;
  final String? lastMessage;

  ChatSession({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.messageCount,
    this.lastMessage,
  });

  factory ChatSession.fromJson(Map<String, dynamic> json) => _$ChatSessionFromJson(json);
}

@JsonSerializable(converters: [UtcDateTimeConverter()])
class ChatMessage {
  final int id;
  final ChatMessageRole role;
  final String content;
  final DateTime createdAt;

  ChatMessage({required this.id, required this.role, required this.content, required this.createdAt});

  factory ChatMessage.fromJson(Map<String, dynamic> json) => _$ChatMessageFromJson(json);
}
