import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:hire_near_fyp/features/chat/domain/entities/chat_entity.dart';
import 'package:hire_near_fyp/features/chat/domain/usecases/chat_usecases.dart';

/// The signed-in user's conversations, kept live from Firestore.
class ChatViewModel extends ChangeNotifier {
  final WatchChats _watchChats;
  final WatchChat _watchChat;
  final WatchMessages _watchMessages;
  final OpenChat _openChat;
  final SendMessage _sendMessage;
  final MarkChatRead _markRead;

  ChatViewModel({
    required WatchChats watchChats,
    required WatchChat watchChat,
    required WatchMessages watchMessages,
    required OpenChat openChat,
    required SendMessage sendMessage,
    required MarkChatRead markRead,
  }) : _watchChats = watchChats,
       _watchChat = watchChat,
       _watchMessages = watchMessages,
       _openChat = openChat,
       _sendMessage = sendMessage,
       _markRead = markRead;

  String _uid = '';
  List<ChatEntity> _chats = [];
  StreamSubscription<List<ChatEntity>>? _sub;
  bool _loaded = false;

  String get uid => _uid;
  List<ChatEntity> get chats => _chats;
  bool get loaded => _loaded;
  int get totalUnread => _chats.fold(0, (sum, c) => sum + c.unreadFor(_uid));

  void start(String uid) {
    _uid = uid;
    _sub?.cancel();
    _sub = _watchChats(uid).listen((list) {
      _chats = list;
      _loaded = true;
      notifyListeners();
    }, onError: (Object e) => debugPrint('Chats stream error: $e'));
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
    _chats = [];
    _loaded = false;
  }

  Stream<ChatEntity?> watchChat(String chatId) => _watchChat(chatId);
  Stream<List<MessageEntity>> watchMessages(String chatId) =>
      _watchMessages(chatId);

  /// Returns the chat id, or null if it could not be opened.
  Future<String?> open(ChatPerson me, ChatPerson other) async {
    try {
      return await _openChat(me, other);
    } catch (e) {
      debugPrint('Open chat error: $e');
      return null;
    }
  }

  Future<bool> send(
    String chatId,
    String receiverId,
    String text, {
    String type = MessageEntity.typeText,
  }) async {
    if (text.trim().isEmpty) return false;
    try {
      await _sendMessage(
        chatId: chatId,
        senderId: _uid,
        receiverId: receiverId,
        text: text.trim(),
        type: type,
      );
      return true;
    } catch (e) {
      debugPrint('Send message error: $e');
      return false;
    }
  }

  /// Voice notes are kept in the message itself (base64), so they work
  /// on the free Firebase plan without Storage. A Firestore document can
  /// hold up to 1 MB, which is why recordings are capped at
  /// [maxVoiceLength] and recorded at a low bit rate.
  static const Duration maxVoiceLength = Duration(seconds: 60);
  static const int maxVoiceBytes = 700 * 1024;

  Future<bool> sendVoice(
    String chatId,
    String receiverId,
    Uint8List bytes,
    Duration length,
  ) async {
    if (bytes.isEmpty || bytes.length > maxVoiceBytes) return false;
    try {
      await _sendMessage(
        chatId: chatId,
        senderId: _uid,
        receiverId: receiverId,
        text: '🎤 Voice message (${voiceLabel(length)})',
        type: MessageEntity.typeVoice,
        audio: base64Encode(bytes),
        durationMs: length.inMilliseconds,
      );
      return true;
    } catch (e) {
      debugPrint('Send voice error: $e');
      return false;
    }
  }

  /// 0:07, 1:00
  static String voiceLabel(Duration d) {
    final s = d.inSeconds;
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }

  Future<void> markRead(String chatId) async {
    try {
      await _markRead(chatId, _uid);
    } catch (e) {
      debugPrint('Mark read error: $e');
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
