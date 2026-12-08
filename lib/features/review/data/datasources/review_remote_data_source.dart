import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hire_near_fyp/core/constants/firestore_collections.dart';

class ReviewRemoteDataSource {
  final FirebaseFirestore _firestore;

  ReviewRemoteDataSource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _reviews =>
      _firestore.collection(FirestoreCollections.reviews);

  Stream<QuerySnapshot<Map<String, dynamic>>> watchForWorker(String id) =>
      _reviews.where('workerId', isEqualTo: id).snapshots();

  /// Adds the review and recalculates the worker's rating in one
  /// transaction, so two reviews at once cannot overwrite each other.
  Future<void> addReview(
    Map<String, dynamic> data,
    String workerId,
    double rating,
  ) {
    final workerRef = _firestore
        .collection(FirestoreCollections.users)
        .doc(workerId);
    final reviewRef = _reviews.doc();
    return _firestore.runTransaction((tx) async {
      final worker = await tx.get(workerRef);
      final oldCount = (worker.data()?['reviewCount'] as num?)?.toInt() ?? 0;
      final oldRating = (worker.data()?['rating'] as num?)?.toDouble() ?? 0;
      final newCount = oldCount + 1;
      final newRating = ((oldRating * oldCount) + rating) / newCount;
      tx.set(reviewRef, data);
      tx.update(workerRef, {
        'reviewCount': newCount,
        'rating': double.parse(newRating.toStringAsFixed(2)),
      });
    });
  }

  Future<void> incrementHelpful(String id) =>
      _reviews.doc(id).update({'helpful': FieldValue.increment(1)});
}
