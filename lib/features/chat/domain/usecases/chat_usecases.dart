import 'package:hire_near_fyp/features/chat/domain/entities/chat_entity.dart';
import 'package:hire_near_fyp/features/chat/domain/repositories/chat_repository.dart';

class WatchChats {
  final ChatRepository _repo;
  WatchChats(this._repo);
  Stream<List<ChatEntity>> call(String uid) => _repo.watchChats(uid);
}

class WatchChat {
  final ChatRepository _repo;
  WatchChat(this._repo);
  Stream<ChatEntity?> call(String chatId) => _repo.watchChat(chatId);
}

class WatchMessages {
  final ChatRepository _repo;
  WatchMessages(this._repo);
  Stream<List<MessageEntity>> call(String chatId) =>
      _repo.watchMessages(chatId);
}

class OpenChat {
  final ChatRepository _repo;
  OpenChat(this._repo);
  Future<String> call(ChatPerson me, ChatPerson other) =>
      _repo.openChat(me, other);
}

class SendMessage {
  final ChatRepository _repo;
  SendMessage(this._repo);
  Future<void> call({
    required String chatId,
    required String senderId,
    required String receiverId,
    required String text,
    String type = MessageEntity.typeText,
    String? audio,
    int? durationMs,
  }) => _repo.sendMessage(
    chatId: chatId,
    senderId: senderId,
    receiverId: receiverId,
    text: text,
    type: type,
    audio: audio,
    durationMs: durationMs,
  );
}

class MarkChatRead {
  final ChatRepository _repo;
  MarkChatRead(this._repo);
  Future<void> call(String chatId, String uid) => _repo.markRead(chatId, uid);
}
