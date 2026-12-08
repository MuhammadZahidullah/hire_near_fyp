import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hire_near_fyp/core/constants/firestore_collections.dart';

/// The only place that reads and writes `users` documents for profiles.
class UserRemoteDataSource {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  UserRemoteDataSource({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection(FirestoreCollections.users);

  String? get currentUid => _auth.currentUser?.uid;

  Stream<DocumentSnapshot<Map<String, dynamic>>> watch(String uid) =>
      _users.doc(uid).snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> watchWorkers() =>
      _users.where('isWorker', isEqualTo: true).snapshots();

  Future<void> update(String uid, Map<String, dynamic> data) =>
      _users.doc(uid).set(data, SetOptions(merge: true));

  Future<void> addToList(String uid, String field, String value) =>
      _users.doc(uid).update({
        field: FieldValue.arrayUnion([value]),
      });

  Future<void> removeFromList(String uid, String field, String value) =>
      _users.doc(uid).update({
        field: FieldValue.arrayRemove([value]),
      });

  Future<void> increment(String uid, String field, num by) =>
      _users.doc(uid).update({field: FieldValue.increment(by)});
}
