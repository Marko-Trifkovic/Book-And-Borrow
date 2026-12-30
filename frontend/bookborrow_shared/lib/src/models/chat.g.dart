// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChatSession _$ChatSessionFromJson(Map<String, dynamic> json) => ChatSession(
  id: (json['id'] as num).toInt(),
  title: json['title'] as String,
  createdAt: const UtcDateTimeConverter().fromJson(json['createdAt'] as String),
  messageCount: (json['messageCount'] as num).toInt(),
  lastMessage: json['lastMessage'] as String?,
);

ChatMessage _$ChatMessageFromJson(Map<String, dynamic> json) => ChatMessage(
  id: (json['id'] as num).toInt(),
  role: $enumDecode(_$ChatMessageRoleEnumMap, json['role']),
  content: json['content'] as String,
  createdAt: const UtcDateTimeConverter().fromJson(json['createdAt'] as String),
);

const _$ChatMessageRoleEnumMap = {
  ChatMessageRole.user: 'User',
  ChatMessageRole.assistant: 'Assistant',
};
