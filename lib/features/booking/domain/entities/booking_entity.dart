/// A booking between a customer and a worker. Pure Dart: no Firebase here.
class BookingEntity {
  final int id;
  final String? userId;

  final String? customerName;
  final String? customerEmail;

  final String? workerId;
  final String? workerSkill;
  final String? firestoreId;
  final String workerName;
  final String role;
  final String location;
  final String date;
  final String time;
  final int price;
  final String status;
  final String imageUrl;

  const BookingEntity({
    required this.id,
    this.userId,
    this.customerName,
    this.customerEmail,
    this.workerId,
    this.workerSkill,
    this.firestoreId,
    required this.workerName,
    required this.role,
    required this.location,
    required this.date,
    required this.time,
    required this.price,
    required this.status,
    required this.imageUrl,
  });

  BookingEntity copyWith({
    int? id,
    String? userId,

    String? customerName,
    String? customerEmail,

    String? workerId,
    String? workerSkill,
    String? firestoreId,

    String? workerName,
    String? role,
    String? location,
    String? date,
    String? time,
    int? price,
    String? status,
    String? imageUrl,
  }) {
    return BookingEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,

      customerName: customerName ?? this.customerName,
      customerEmail: customerEmail ?? this.customerEmail,

      workerId: workerId ?? this.workerId,
      workerSkill: workerSkill ?? this.workerSkill,
      firestoreId: firestoreId ?? this.firestoreId,
      workerName: workerName ?? this.workerName,
      role: role ?? this.role,
      location: location ?? this.location,
      date: date ?? this.date,
      time: time ?? this.time,
      price: price ?? this.price,
      status: status ?? this.status,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}
