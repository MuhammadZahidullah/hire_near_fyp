/// The status values a booking can have in Firestore.
class BookingStatus {
  BookingStatus._();

  static const String pending = 'pending';
  static const String accepted = 'accepted';
  static const String completed = 'completed';
  static const String rejected = 'rejected';
  static const String cancelled = 'cancelled';
}
