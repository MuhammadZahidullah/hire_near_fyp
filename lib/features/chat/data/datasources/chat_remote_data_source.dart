import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hire_near_fyp/core/constants/firestore_collections.dart';

/// The only place that talks to `chats` and their `messages`.
class ChatRemoteDataSource {
  final FirebaseFirestore _firestore;

  ChatRemoteDataSource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _chats =>
      _firestore.collection(FirestoreCollections.chats);

  Stream<QuerySnapshot<Map<String, dynamic>>> watchChats(String uid) =>
      _chats.where('participants', arrayContains: uid).snapshots();

  Stream<DocumentSnapshot<Map<String, dynamic>>> watchChat(String id) =>
      _chats.doc(id).snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> watchMessages(String chatId) =>
      _chats
          .doc(chatId)
          .collection(FirestoreCollections.messages)
          .orderBy('createdAt')
          .snapshots();

  Future<void> upsertChat(String chatId, Map<String, dynamic> data) =>
      _chats.doc(chatId).set(data, SetOptions(merge: true));

  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String receiverId,
    required String text,
    required String type,
    String? audio,
    int? durationMs,
  }) {
    final batch = _firestore.batch();
    final messageRef = _chats
        .doc(chatId)
        .collection(FirestoreCollections.messages)
        .doc();
    batch.set(messageRef, {
      'senderId': senderId,
      'text': text,
      'type': type,
      'createdAt': FieldValue.serverTimestamp(),
      if (audio != null) 'audio': audio,
      if (durationMs != null) 'durationMs': durationMs,
    });
    batch.update(_chats.doc(chatId), {
      'lastMessage': text,
      'lastSenderId': senderId,
      'lastMessageAt': FieldValue.serverTimestamp(),
      'unread.$receiverId': FieldValue.increment(1),
      'lastRead.$senderId': FieldValue.serverTimestamp(),
    });
    return batch.commit();
  }

  Future<void> markRead(String chatId, String uid) =>
      _chats.doc(chatId).update({
        'unread.$uid': 0,
        'lastRead.$uid': FieldValue.serverTimestamp(),
      });
}
