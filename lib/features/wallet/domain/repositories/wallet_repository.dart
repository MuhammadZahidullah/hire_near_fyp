import 'package:hire_near_fyp/features/wallet/domain/entities/wallet_transaction.dart';

abstract class WalletRepository {
  Stream<List<WalletTransaction>> watchTransactions(String workerId);
  Future<void> addTransaction(WalletTransaction transaction);
}
