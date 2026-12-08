import 'package:flutter_test/flutter_test.dart';
import 'package:hire_near_fyp/features/wallet/domain/entities/wallet_transaction.dart';

WalletTransaction _t(String type, int amount, DateTime at) => WalletTransaction(
  workerId: 'w1',
  type: type,
  amount: amount,
  title: '',
  subtitle: '',
  status: WalletTransaction.statusCompleted,
  createdAt: at,
);

void main() {
  test('balance, this month and growth', () {
    final now = DateTime(2025, 12, 10);
    final summary = WalletSummary.from([
      _t(WalletTransaction.typeEarning, 1000, DateTime(2025, 11, 5)),
      _t(WalletTransaction.typeEarning, 1500, DateTime(2025, 12, 3)),
      _t(WalletTransaction.typeEarning, 500, DateTime(2025, 12, 9)),
      _t(WalletTransaction.typeWithdrawal, 700, DateTime(2025, 12, 9)),
    ], now);

    expect(summary.totalEarnings, 3000);
    expect(summary.withdrawn, 700);
    expect(summary.balance, 2300);
    expect(summary.thisMonth, 2000);
    expect(summary.growthPercent, 100);
    expect(summary.weekly, [1500, 500, 0, 0]);
    expect(summary.monthly.last.$2, 2000);
  });
}
