/// A conversation between two users. Pure Dart: no Firebase here.
class ChatEntity {
  final String id;
  final List<String> participants;
  final Map<String, String> names;
  final Map<String, String?> avatars;
  final Map<String, String> phones;
  final String lastMessage;
  final String lastSenderId;
  final DateTime? lastMessageAt;
  final Map<String, int> unread;
  final Map<String, DateTime> lastRead;

  const ChatEntity({
    required this.id,
    required this.participants,
    required this.names,
    this.avatars = const {},
    this.phones = const {},
    this.lastMessage = '',
    this.lastSenderId = '',
    this.lastMessageAt,
    this.unread = const {},
    this.lastRead = const {},
  });

  String otherId(String me) =>
      participants.firstWhere((p) => p != me, orElse: () => me);
  String otherName(String me) => names[otherId(me)] ?? 'User';
  String? otherAvatar(String me) => avatars[otherId(me)];
  String otherPhone(String me) => phones[otherId(me)] ?? '';
  int unreadFor(String me) => unread[me] ?? 0;
}

/// One chat message.
class MessageEntity {
  static const String typeText = 'text';
  static const String typeLocation = 'location';
  static const String typeVoice = 'voice';

  final String id;
  final String senderId;
  final String text;
  final String type;
  final DateTime createdAt;

  /// Voice notes only: the recorded audio (AAC, base64) and its length.
  final String? audio;
  final int durationMs;

  const MessageEntity({
    this.id = '',
    required this.senderId,
    required this.text,
    this.type = typeText,
    required this.createdAt,
    this.audio,
    this.durationMs = 0,
  });

  bool get isVoice => type == typeVoice && (audio?.isNotEmpty ?? false);
  Duration get duration => Duration(milliseconds: durationMs);
}

/// The two people in a chat, used to start one.
class ChatPerson {
  final String id;
  final String name;
  final String? avatarUrl;
  final String phone;

  const ChatPerson({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.phone = '',
  });
}
