import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hire_near_fyp/features/wallet/domain/entities/wallet_transaction.dart';

class WalletTransactionModel {
  WalletTransactionModel._();

  static Map<String, dynamic> toMap(WalletTransaction t) => {
    'workerId': t.workerId,
    'type': t.type,
    'amount': t.amount,
    'title': t.title,
    'subtitle': t.subtitle,
    'status': t.status,
    'createdAt': FieldValue.serverTimestamp(),
  };

  static WalletTransaction fromMap(Map<String, dynamic> map, String id) {
    final created = map['createdAt'];
    return WalletTransaction(
      id: id,
      workerId: map['workerId'] ?? '',
      type: map['type'] ?? WalletTransaction.typeEarning,
      amount: (map['amount'] as num?)?.toInt() ?? 0,
      title: map['title'] ?? '',
      subtitle: map['subtitle'] ?? '',
      status: map['status'] ?? WalletTransaction.statusCompleted,
      createdAt: created is Timestamp ? created.toDate() : DateTime.now(),
    );
  }
}
