/// One in-app notification. Pure Dart: no Firebase here.
class NotificationEntity {
  static const String typeBooking = 'booking';
  static const String typeMessage = 'message';
  static const String typeOffer = 'offer';
  static const String typeReview = 'review';
  static const String typeAccount = 'account';
  static const String typeCancel = 'cancel';

  final String id;

  /// Who sees it.
  final String userId;
  final String title;
  final String body;
  final String type;
  final String? bookingId;
  final String? chatId;
  final bool read;
  final DateTime createdAt;

  const NotificationEntity({
    this.id = '',
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    this.bookingId,
    this.chatId,
    this.read = false,
    required this.createdAt,
  });
}
