import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hire_near_fyp/core/constants/firestore_collections.dart';

class NotificationRemoteDataSource {
  final FirebaseFirestore _firestore;

  NotificationRemoteDataSource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection(FirestoreCollections.notifications);

  Stream<QuerySnapshot<Map<String, dynamic>>> watchFor(String uid) =>
      _col.where('userId', isEqualTo: uid).snapshots();

  Future<void> add(Map<String, dynamic> data) => _col.add(data);

  Future<void> markRead(String id) => _col.doc(id).update({'read': true});

  Future<void> markManyRead(List<String> ids) {
    final batch = _firestore.batch();
    for (final id in ids) {
      batch.update(_col.doc(id), {'read': true});
    }
    return batch.commit();
  }
}
