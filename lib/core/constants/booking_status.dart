/// The status values a booking can have in Firestore, in the order a
/// booking normally moves through them.
class BookingStatus {
  BookingStatus._();

  static const String pending = 'pending';
  static const String accepted = 'accepted';
  static const String onTheWay = 'onTheWay';
  static const String inProgress = 'inProgress';
  static const String completed = 'completed';
  static const String rejected = 'rejected';
  static const String cancelled = 'cancelled';

  /// Statuses where the job is still going on.
  static const List<String> active = [accepted, onTheWay, inProgress];

  static String label(String status) {
    switch (status) {
      case pending:
        return 'Pending';
      case accepted:
        return 'Accepted';
      case onTheWay:
        return 'On the Way';
      case inProgress:
        return 'In Progress';
      case completed:
        return 'Completed';
      case rejected:
        return 'Rejected';
      case cancelled:
        return 'Cancelled';
      default:
        return status;
    }
  }
}
