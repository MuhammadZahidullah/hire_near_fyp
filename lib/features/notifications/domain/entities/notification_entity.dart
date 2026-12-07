class NotificationEntity {
  final int id;
  final String title;
  final String message;
  final String type; // 'booking' 'cancel' 'general'
  final DateTime time;
  final bool isRead;

  NotificationEntity({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.time,
    this.isRead = false, // default not read
  });

  // copyWith for updating isRead
  NotificationEntity copyWith({bool? isRead}) {
    return NotificationEntity(
      id: id,
      title: title,
      message: message,
      type: type,
      time: time,
      isRead: isRead ?? this.isRead,
    );
  }
}
