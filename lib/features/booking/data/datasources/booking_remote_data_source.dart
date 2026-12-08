import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hire_near_fyp/core/constants/firestore_collections.dart';

/// The only place that talks to the Firestore `bookings` collection.
class BookingRemoteDataSource {
  final FirebaseFirestore _firestore;

  BookingRemoteDataSource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _bookings =>
      _firestore.collection(FirestoreCollections.bookings);

  /// Adds a booking with the server time as `createdAt`; returns its id.
  Future<String> add(Map<String, dynamic> data) async {
    final doc = await _bookings.add({
      ...data,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchWhere(
    String field,
    String uid,
  ) => _bookings.where(field, isEqualTo: uid).snapshots();

  Stream<DocumentSnapshot<Map<String, dynamic>>> watch(String id) =>
      _bookings.doc(id).snapshots();

  /// Updates fields; a `null` value in [timeField] is replaced by the
  /// server time.
  Future<void> update(
    String id,
    Map<String, dynamic> data, {
    String? timeField,
  }) => _bookings.doc(id).update({
    ...data,
    if (timeField != null) timeField: FieldValue.serverTimestamp(),
  });
}
