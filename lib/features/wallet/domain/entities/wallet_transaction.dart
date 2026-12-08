/// A money movement in a worker's wallet. Pure Dart: no Firebase here.
class WalletTransaction {
  static const String typeEarning = 'earning';
  static const String typeWithdrawal = 'withdrawal';
  static const String typeBonus = 'bonus';

  static const String statusCompleted = 'completed';
  static const String statusProcessing = 'processing';

  final String id;
  final String workerId;
  final String type;
  final int amount;
  final String title;

  /// Booking code, or the withdrawal method.
  final String subtitle;
  final String status;
  final DateTime createdAt;

  const WalletTransaction({
    this.id = '',
    required this.workerId,
    required this.type,
    required this.amount,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.createdAt,
  });

  bool get isIncome => type != typeWithdrawal;
}

/// Totals worked out from a worker's transactions.
class WalletSummary {
  final int totalEarnings;
  final int withdrawn;
  final int thisMonth;

  /// Earnings for the last six months, oldest first: (month, amount).
  final List<(DateTime, int)> monthly;

  /// Earnings this month by week: days 1-7, 8-14, 15-21, 22-end.
  final List<int> weekly;

  /// Change from last month to this month, in percent.
  final int growthPercent;

  const WalletSummary({
    required this.totalEarnings,
    required this.withdrawn,
    required this.thisMonth,
    required this.monthly,
    required this.weekly,
    required this.growthPercent,
  });

  int get balance => totalEarnings - withdrawn;

  factory WalletSummary.from(List<WalletTransaction> list, DateTime now) {
    var earned = 0;
    var withdrawn = 0;
    final months = [
      for (var i = 5; i >= 0; i--) DateTime(now.year, now.month - i),
    ];
    final monthTotals = List<int>.filled(6, 0);
    final weeks = List<int>.filled(4, 0);

    for (final t in list) {
      if (t.isIncome) {
        earned += t.amount;
        for (var i = 0; i < months.length; i++) {
          if (t.createdAt.year == months[i].year &&
              t.createdAt.month == months[i].month) {
            monthTotals[i] += t.amount;
          }
        }
        if (t.createdAt.year == now.year && t.createdAt.month == now.month) {
          final week = ((t.createdAt.day - 1) ~/ 7).clamp(0, 3).toInt();
          weeks[week] += t.amount;
        }
      } else {
        withdrawn += t.amount;
      }
    }

    final last = monthTotals[4];
    final current = monthTotals[5];
    final growth = last == 0
        ? (current > 0 ? 100 : 0)
        : (((current - last) / last) * 100).round();

    return WalletSummary(
      totalEarnings: earned,
      withdrawn: withdrawn,
      thisMonth: current,
      monthly: [for (var i = 0; i < 6; i++) (months[i], monthTotals[i])],
      weekly: weeks,
      growthPercent: growth,
    );
  }
}
