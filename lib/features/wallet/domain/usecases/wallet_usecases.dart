import 'package:hire_near_fyp/features/wallet/domain/entities/wallet_transaction.dart';
import 'package:hire_near_fyp/features/wallet/domain/repositories/wallet_repository.dart';

class WatchTransactions {
  final WalletRepository _repo;
  WatchTransactions(this._repo);
  Stream<List<WalletTransaction>> call(String workerId) =>
      _repo.watchTransactions(workerId);
}

/// Records the payment for a finished booking.
class RecordEarning {
  final WalletRepository _repo;
  RecordEarning(this._repo);
  Future<void> call({
    required String workerId,
    required String bookingCode,
    required int amount,
  }) => _repo.addTransaction(
    WalletTransaction(
      workerId: workerId,
      type: WalletTransaction.typeEarning,
      amount: amount,
      title: 'Booking Payment',
      subtitle: '#$bookingCode',
      status: WalletTransaction.statusCompleted,
      createdAt: DateTime.now(),
    ),
  );
}

/// Saves a withdrawal request as "processing". Paying it out is done
/// by hand outside the app.
class RequestWithdrawal {
  final WalletRepository _repo;
  RequestWithdrawal(this._repo);
  Future<void> call({
    required String workerId,
    required int amount,
    required String method,
  }) => _repo.addTransaction(
    WalletTransaction(
      workerId: workerId,
      type: WalletTransaction.typeWithdrawal,
      amount: amount,
      title: 'Withdrawal Request',
      subtitle: method,
      status: WalletTransaction.statusProcessing,
      createdAt: DateTime.now(),
    ),
  );
}
