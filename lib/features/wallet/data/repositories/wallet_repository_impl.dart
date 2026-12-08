import 'package:hire_near_fyp/features/wallet/data/datasources/wallet_remote_data_source.dart';
import 'package:hire_near_fyp/features/wallet/data/models/wallet_transaction_model.dart';
import 'package:hire_near_fyp/features/wallet/domain/entities/wallet_transaction.dart';
import 'package:hire_near_fyp/features/wallet/domain/repositories/wallet_repository.dart';

class WalletRepositoryImpl implements WalletRepository {
  final WalletRemoteDataSource _remote;
  WalletRepositoryImpl(this._remote);

  @override
  Stream<List<WalletTransaction>> watchTransactions(String workerId) =>
      _remote.watchFor(workerId).map((snap) {
        final list = [
          for (final doc in snap.docs)
            WalletTransactionModel.fromMap(doc.data(), doc.id),
        ];
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return list;
      });

  @override
  Future<void> addTransaction(WalletTransaction transaction) =>
      _remote.add(WalletTransactionModel.toMap(transaction));
}
