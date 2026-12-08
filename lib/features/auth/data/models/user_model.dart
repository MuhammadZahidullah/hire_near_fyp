import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hire_near_fyp/features/auth/domain/entities/user_entity.dart';

/// Converts [UserEntity] to and from a Firestore `users` document.
class UserModel {
  UserModel._();

  static Map<String, dynamic> toMap(UserEntity user) {
    return {
      'id': user.id,
      'name': user.name,
      'email': user.email,
      'phone': user.phone,
      'location': user.location,
      'city': user.city,
      'area': user.area,
      'activeRole': user.activeRole,
      'isWorker': user.isWorker,
      'avatarUrl': user.avatarUrl,
      'bookings': user.bookings,
      'rating': user.rating,
      'reviewCount': user.reviewCount,
      'totalSpent': user.totalSpent,
      'skill': user.skill,
      'experience': user.experience,
      'price': user.price,
      'priceType': user.priceType,
      'description': user.description,
      'services': user.services,
      'portfolio': user.portfolio,
      'availability': user.availability,
      'isVerified': user.isVerified,
      'isOnline': user.isOnline,
      'jobsCompleted': user.jobsCompleted,
      'favoriteWorkerIds': user.favoriteWorkerIds,
      'notificationsEnabled': user.notificationsEnabled,
      'locationEnabled': user.locationEnabled,
      'createdAt': user.createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(user.createdAt!),
    };
  }

  /// The worker part of a user document, written by "Become a
  /// Professional" and the worker's edit screens.
  static Map<String, dynamic> workerProfileMap(UserEntity user) {
    return {
      'name': user.name,
      'phone': user.phone,
      'city': user.city,
      'area': user.area,
      'location': user.displayLocation,
      'isWorker': true,
      'activeRole': 'worker',
      'skill': user.skill,
      'experience': user.experience,
      'price': user.price,
      'priceType': user.priceType,
      'description': user.description,
      'services': user.services,
      'availability': user.availability,
    };
  }

  static UserEntity fromMap(Map<String, dynamic> map, {String? docId}) {
    final created = map['createdAt'];
    return UserEntity(
      id: (map['id'] as String?)?.isNotEmpty == true
          ? map['id'] as String
          : (docId ?? ''),
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      location: map['location'] ?? '',
      city: map['city'] ?? '',
      area: map['area'] ?? '',
      activeRole: map['activeRole'] ?? 'user',
      isWorker: map['isWorker'] ?? false,
      avatarUrl: map['avatarUrl'],
      bookings: (map['bookings'] as num?)?.toInt() ?? 0,
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (map['reviewCount'] as num?)?.toInt() ?? 0,
      totalSpent: (map['totalSpent'] as num?)?.toDouble() ?? 0,
      skill: map['skill'],
      experience: map['experience'],
      price: (map['price'] as num?)?.toInt(),
      priceType: map['priceType'] ?? 'hourly',
      description: map['description'],
      services: List<String>.from(map['services'] ?? const []),
      portfolio: List<String>.from(map['portfolio'] ?? const []),
      availability: map['availability'] ?? 'Mon - Sat • 9:00 AM - 9:00 PM',
      isVerified: map['isVerified'] ?? false,
      isOnline: map['isOnline'] ?? false,
      jobsCompleted: (map['jobsCompleted'] as num?)?.toInt() ?? 0,
      favoriteWorkerIds: List<String>.from(
        map['favoriteWorkerIds'] ?? const [],
      ),
      notificationsEnabled: map['notificationsEnabled'] ?? true,
      locationEnabled: map['locationEnabled'] ?? true,
      createdAt: created is Timestamp ? created.toDate() : null,
    );
  }
}
