import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hire_near_fyp/core/constants/firestore_collections.dart';

/// The only place that talks to Firebase Auth and the `users` collection.
class AuthRemoteDataSource {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthRemoteDataSource({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection(FirestoreCollections.users);

  /// UID of the signed-in Firebase user, or null.
  String? get currentUid => _auth.currentUser?.uid;

  Future<String> createAccount(String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return credential.user!.uid;
  }

  Future<String> signIn(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return credential.user!.uid;
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> sendPasswordResetEmail(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  Future<void> setUserDoc(String uid, Map<String, dynamic> data) =>
      _users.doc(uid).set(data);

  Future<void> updateUserDoc(String uid, Map<String, dynamic> data) =>
      _users.doc(uid).update(data);

  Future<DocumentSnapshot<Map<String, dynamic>>> getUserDoc(String uid) =>
      _users.doc(uid).get();
}
