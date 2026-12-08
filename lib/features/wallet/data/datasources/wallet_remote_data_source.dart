import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hire_near_fyp/core/constants/firestore_collections.dart';

class WalletRemoteDataSource {
  final FirebaseFirestore _firestore;

  WalletRemoteDataSource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection(FirestoreCollections.transactions);

  Stream<QuerySnapshot<Map<String, dynamic>>> watchFor(String workerId) =>
      _col.where('workerId', isEqualTo: workerId).snapshots();

  Future<void> add(Map<String, dynamic> data) => _col.add(data);
}
