import 'package:hire_near_fyp/features/chat/domain/entities/chat_entity.dart';

abstract class ChatRepository {
  /// Same id for the same two people, whoever starts the chat.
  String chatIdFor(String a, String b);

  Stream<List<ChatEntity>> watchChats(String uid);
  Stream<ChatEntity?> watchChat(String chatId);
  Stream<List<MessageEntity>> watchMessages(String chatId);

  /// Creates the chat if needed and returns its id.
  Future<String> openChat(ChatPerson me, ChatPerson other);

  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String receiverId,
    required String text,
    String type,
    String? audio,
    int? durationMs,
  });

  Future<void> markRead(String chatId, String uid);
}
