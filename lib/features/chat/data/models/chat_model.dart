import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hire_near_fyp/features/chat/domain/entities/chat_entity.dart';

class ChatModel {
  ChatModel._();

  static DateTime? _date(dynamic v) => v is Timestamp ? v.toDate() : null;

  static ChatEntity chatFromMap(Map<String, dynamic> map, String id) {
    final lastReadRaw = Map<String, dynamic>.from(map['lastRead'] ?? {});
    return ChatEntity(
      id: id,
      participants: List<String>.from(map['participants'] ?? const []),
      names: Map<String, String>.from(map['names'] ?? const {}),
      avatars: Map<String, String?>.from(map['avatars'] ?? const {}),
      phones: Map<String, String>.from(map['phones'] ?? const {}),
      lastMessage: map['lastMessage'] ?? '',
      lastSenderId: map['lastSenderId'] ?? '',
      lastMessageAt: _date(map['lastMessageAt']),
      unread: {
        for (final e in Map<String, dynamic>.from(map['unread'] ?? {}).entries)
          e.key: (e.value as num).toInt(),
      },
      lastRead: {
        for (final e in lastReadRaw.entries)
          if (e.value is Timestamp) e.key: (e.value as Timestamp).toDate(),
      },
    );
  }

  static MessageEntity messageFromMap(Map<String, dynamic> map, String id) {
    return MessageEntity(
      id: id,
      senderId: map['senderId'] ?? '',
      text: map['text'] ?? '',
      type: map['type'] ?? MessageEntity.typeText,
      createdAt: _date(map['createdAt']) ?? DateTime.now(),
      audio: map['audio'] as String?,
      durationMs: (map['durationMs'] as num?)?.toInt() ?? 0,
    );
  }
}
