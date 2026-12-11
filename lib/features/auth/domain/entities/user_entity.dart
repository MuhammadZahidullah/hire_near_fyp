/// A HireNear user: a customer, a worker, or both. Pure Dart: no Firebase.
///
/// Workers are users with [isWorker] true; the worker-only fields
/// (skill, services, price ...) are empty for customers.
class UserEntity {
  final String id;
  final String name;
  final String email;
  final String phone;

  /// 'user' (customer mode) or 'worker' (worker mode).
  final String activeRole;
  final bool isWorker;

  final String location;
  final String city;
  final String area;
  final String? avatarUrl;

  // Customer counters kept for older data.
  final int bookings;
  final double totalSpent;

  // Worker profile.
  final String? skill;
  final String? experience;
  final int? price;

  /// 'hourly' or 'fixed'.
  final String priceType;
  final String? description;
  final List<String> services;
  final List<String> portfolio;
  final String availability;
  final bool isVerified;
  final bool isOnline;
  final double rating;
  final int reviewCount;
  final int jobsCompleted;

  // Both roles.
  final List<String> favoriteWorkerIds;
  final bool notificationsEnabled;
  final bool locationEnabled;
  final DateTime? createdAt;

  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.location,
    required this.activeRole,
    required this.isWorker,
    this.city = '',
    this.area = '',
    this.avatarUrl,
    this.bookings = 0,
    this.rating = 0.0,
    this.totalSpent = 0,
    this.skill,
    this.experience,
    this.price,
    this.priceType = 'hourly',
    this.description,
    this.services = const [],
    this.portfolio = const [],
    this.availability = 'Mon - Sat • 9:00 AM - 9:00 PM',
    this.isVerified = false,
    this.isOnline = false,
    this.reviewCount = 0,
    this.jobsCompleted = 0,
    this.favoriteWorkerIds = const [],
    this.notificationsEnabled = true,
    this.locationEnabled = true,
    this.createdAt,
  });

  bool get isWorkerMode => activeRole == 'worker';

  /// "F-8, Islamabad", or whatever part is known.
  String get displayLocation {
    final parts = [area, city].where((p) => p.trim().isNotEmpty).toList();
    if (parts.isNotEmpty) return parts.join(', ');
    if (location.trim().isNotEmpty && location != 'Not set') return location;
    return 'Pakistan';
  }

  /// "Plumber" -> "Professional Plumber"
  String get professionTitle =>
      (skill == null || skill!.isEmpty) ? 'Professional' : 'Professional $skill';

  int get priceOrZero => price ?? 0;

  /// A worker can be booked only once they have a profession and a price.
  bool get hasWorkerProfile => (skill ?? '').isNotEmpty && priceOrZero > 0;

  String get priceUnit => priceType == 'fixed' ? '' : '/hr';

  UserEntity copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? location,
    String? activeRole,
    bool? isWorker,
    String? city,
    String? area,
    String? avatarUrl,
    int? bookings,
    double? rating,
    double? totalSpent,
    String? skill,
    String? experience,
    int? price,
    String? priceType,
    String? description,
    List<String>? services,
    List<String>? portfolio,
    String? availability,
    bool? isVerified,
    bool? isOnline,
    int? reviewCount,
    int? jobsCompleted,
    List<String>? favoriteWorkerIds,
    bool? notificationsEnabled,
    bool? locationEnabled,
    DateTime? createdAt,
  }) {
    return UserEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      location: location ?? this.location,
      activeRole: activeRole ?? this.activeRole,
      isWorker: isWorker ?? this.isWorker,
      city: city ?? this.city,
      area: area ?? this.area,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bookings: bookings ?? this.bookings,
      rating: rating ?? this.rating,
      totalSpent: totalSpent ?? this.totalSpent,
      skill: skill ?? this.skill,
      experience: experience ?? this.experience,
      price: price ?? this.price,
      priceType: priceType ?? this.priceType,
      description: description ?? this.description,
      services: services ?? this.services,
      portfolio: portfolio ?? this.portfolio,
      availability: availability ?? this.availability,
      isVerified: isVerified ?? this.isVerified,
      isOnline: isOnline ?? this.isOnline,
      reviewCount: reviewCount ?? this.reviewCount,
      jobsCompleted: jobsCompleted ?? this.jobsCompleted,
      favoriteWorkerIds: favoriteWorkerIds ?? this.favoriteWorkerIds,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      locationEnabled: locationEnabled ?? this.locationEnabled,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
