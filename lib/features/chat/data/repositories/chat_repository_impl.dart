import 'package:hire_near_fyp/features/chat/data/datasources/chat_remote_data_source.dart';
import 'package:hire_near_fyp/features/chat/data/models/chat_model.dart';
import 'package:hire_near_fyp/features/chat/domain/entities/chat_entity.dart';
import 'package:hire_near_fyp/features/chat/domain/repositories/chat_repository.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource _remote;
  ChatRepositoryImpl(this._remote);

  @override
  String chatIdFor(String a, String b) {
    final ids = [a, b]..sort();
    return ids.join('_');
  }

  @override
  Stream<List<ChatEntity>> watchChats(String uid) =>
      _remote.watchChats(uid).map((snap) {
        final list = [
          for (final doc in snap.docs)
            ChatModel.chatFromMap(doc.data(), doc.id),
        ];
        list.sort(
          (a, b) => (b.lastMessageAt ?? DateTime(2000)).compareTo(
            a.lastMessageAt ?? DateTime(2000),
          ),
        );
        return list;
      });

  @override
  Stream<ChatEntity?> watchChat(String chatId) => _remote
      .watchChat(chatId)
      .map(
        (doc) =>
            doc.exists ? ChatModel.chatFromMap(doc.data()!, doc.id) : null,
      );

  @override
  Stream<List<MessageEntity>> watchMessages(String chatId) =>
      _remote.watchMessages(chatId).map(
        (snap) => [
          for (final doc in snap.docs)
            ChatModel.messageFromMap(doc.data(), doc.id),
        ],
      );

  @override
  Future<String> openChat(ChatPerson me, ChatPerson other) async {
    final id = chatIdFor(me.id, other.id);
    await _remote.upsertChat(id, {
      'participants': [me.id, other.id],
      'names': {me.id: me.name, other.id: other.name},
      'avatars': {me.id: me.avatarUrl, other.id: other.avatarUrl},
      'phones': {me.id: me.phone, other.id: other.phone},
    });
    return id;
  }

  @override
  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String receiverId,
    required String text,
    String type = MessageEntity.typeText,
    String? audio,
    int? durationMs,
  }) => _remote.sendMessage(
    chatId: chatId,
    senderId: senderId,
    receiverId: receiverId,
    text: text,
    type: type,
    audio: audio,
    durationMs: durationMs,
  );

  @override
  Future<void> markRead(String chatId, String uid) =>
      _remote.markRead(chatId, uid);
}
