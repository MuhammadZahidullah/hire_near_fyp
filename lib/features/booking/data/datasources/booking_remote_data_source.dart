import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hire_near_fyp/core/constants/firestore_collections.dart';

/// The only place that talks to the Firestore `bookings` collection.
class BookingRemoteDataSource {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  BookingRemoteDataSource({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _bookings =>
      _firestore.collection(FirestoreCollections.bookings);

  String? get currentUid => _auth.currentUser?.uid;

  /// Adds a booking and returns its document id.
  /// [serverTimestampField] gets the server time.
  Future<String> add(
    Map<String, dynamic> data, {
    String serverTimestampField = 'createdAt',
  }) async {
    final docRef = await _bookings.add({
      ...data,
      serverTimestampField: FieldValue.serverTimestamp(),
    });
    return docRef.id;
  }

  Future<QuerySnapshot<Map<String, dynamic>>> getForUser(String uid) =>
      _bookings.where('userId', isEqualTo: uid).get();

  Future<QuerySnapshot<Map<String, dynamic>>> getAll() => _bookings.get();

  Future<void> updateStatus(String docId, String status) =>
      _bookings.doc(docId).update({'status': status});
}
