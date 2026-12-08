import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hire_near_fyp/features/wallet/domain/entities/wallet_transaction.dart';
import 'package:hire_near_fyp/features/wallet/domain/usecases/wallet_usecases.dart';

enum TransactionFilter { all, earnings, withdrawals, others }

extension TransactionFilterX on TransactionFilter {
  String get label {
    switch (this) {
      case TransactionFilter.all:
        return 'All';
      case TransactionFilter.earnings:
        return 'Earnings';
      case TransactionFilter.withdrawals:
        return 'Withdrawals';
      case TransactionFilter.others:
        return 'Others';
    }
  }

  bool matches(WalletTransaction t) {
    switch (this) {
      case TransactionFilter.all:
        return true;
      case TransactionFilter.earnings:
        return t.type == WalletTransaction.typeEarning;
      case TransactionFilter.withdrawals:
        return t.type == WalletTransaction.typeWithdrawal;
      case TransactionFilter.others:
        return t.type == WalletTransaction.typeBonus;
    }
  }
}

/// The signed-in worker's earnings and withdrawals.
class WalletViewModel extends ChangeNotifier {
  final WatchTransactions _watch;
  final RequestWithdrawal _requestWithdrawal;

  WalletViewModel({
    required WatchTransactions watch,
    required RequestWithdrawal requestWithdrawal,
  }) : _watch = watch,
       _requestWithdrawal = requestWithdrawal;

  String _uid = '';
  List<WalletTransaction> _items = [];
  StreamSubscription<List<WalletTransaction>>? _sub;
  bool _loaded = false;
  bool _isSaving = false;

  List<WalletTransaction> get transactions => _items;
  bool get loaded => _loaded;
  bool get isSaving => _isSaving;
  WalletSummary get summary => WalletSummary.from(_items, DateTime.now());

  List<WalletTransaction> filtered(TransactionFilter f) =>
      _items.where(f.matches).toList();

  int get thisYearEarnings {
    final year = DateTime.now().year;
    return _items
        .where((t) => t.isIncome && t.createdAt.year == year)
        .fold(0, (sum, t) => sum + t.amount);
  }

  void start(String uid) {
    _uid = uid;
    _sub?.cancel();
    _sub = _watch(uid).listen((list) {
      _items = list;
      _loaded = true;
      notifyListeners();
    }, onError: (Object e) => debugPrint('Wallet stream error: $e'));
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
    _items = [];
    _loaded = false;
  }

  /// Returns an error message, or null if the request was saved.
  Future<String?> withdraw(int amount, String method) async {
    if (amount <= 0) return 'Enter an amount';
    if (amount > summary.balance) return 'Amount is more than your balance';
    _isSaving = true;
    notifyListeners();
    try {
      await _requestWithdrawal(workerId: _uid, amount: amount, method: method);
      return null;
    } catch (e) {
      debugPrint('Withdraw error: $e');
      return 'Could not send the request. Please try again.';
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
