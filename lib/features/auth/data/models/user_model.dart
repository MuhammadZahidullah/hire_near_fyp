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
      'activeRole': user.activeRole,
      'isWorker': user.isWorker,
      'avatarUrl': user.avatarUrl,
      'bookings': user.bookings,
      'rating': user.rating,
      'totalSpent': user.totalSpent,
      'skill': user.skill,
      'experience': user.experience,
      'price': user.price,
      'description': user.description,
    };
  }

  static UserEntity fromMap(Map<String, dynamic> map) {
    return UserEntity(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      location: map['location'] ?? '',
      activeRole: map['activeRole'] ?? 'user',
      isWorker: map['isWorker'] ?? false,
      avatarUrl: map['avatarUrl'],
      bookings: map['bookings'] ?? 0,
      rating: map['rating']?.toDouble() ?? 0.0,
      totalSpent: map['totalSpent']?.toDouble() ?? 0,
      skill: map['skill'],
      experience: map['experience'],
      price: map['price'],
      description: map['description'],
    );
  }
}
