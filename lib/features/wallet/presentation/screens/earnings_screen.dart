import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/utils/formatters.dart';
import 'package:hire_near_fyp/core/widgets/hn_background.dart';
import 'package:hire_near_fyp/core/widgets/hn_logo.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/booking/presentation/widgets/booking_widgets.dart';
import 'package:hire_near_fyp/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:hire_near_fyp/features/profile/presentation/viewmodels/profile_view_model.dart';
import 'package:hire_near_fyp/features/wallet/presentation/screens/transaction_history_screen.dart';
import 'package:hire_near_fyp/features/wallet/presentation/viewmodels/wallet_view_model.dart';
import 'package:hire_near_fyp/features/wallet/presentation/widgets/earnings_charts.dart';
import 'package:hire_near_fyp/features/wallet/presentation/widgets/transaction_tile.dart';
import 'package:hire_near_fyp/features/worker/presentation/viewmodels/worker_dashboard_view_model.dart';
import 'package:provider/provider.dart';

/// The worker's "Earnings & Wallet" tab.
class EarningsScreen extends StatelessWidget {
  const EarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wallet = context.watch<WalletViewModel>();
    final user = context.watch<ProfileViewModel>().user;
    final completed = context.watch<WorkerDashboardViewModel>().completedCount;
    final s = wallet.summary;

    return HnBackground(
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const Row(
              children: [
                SizedBox(width: 46),
                Expanded(
                  child: Center(child: HnWordmark(tagline: 'Work • Earn • Grow')),
                ),
                NotificationBell(),
              ],
            ),
            const SizedBox(height: 10),
            const HnPageTitle(
              title: 'Earnings & Wallet',
              subtitle: 'Track your earnings and manage payouts',
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.fromLTRB(18, 18, 14, 18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: const LinearGradient(
                  colors: [AppColors.authGreen, AppColors.authGreenDark],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.authGreen.withValues(alpha: 0.3),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.account_balance_wallet, color: Colors.white, size: 46),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Available Balance',
                          style: hnStyle(14, color: Colors.white),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            Fmt.pkr(s.balance),
                            style: hnStyle(28, weight: FontWeight.w800, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Material(
                    color: Colors.white,
                    shape: const StadiumBorder(),
                    child: InkWell(
                      customBorder: const StadiumBorder(),
                      onTap: () => showWithdrawSheet(context),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        child: Row(
                          children: [
                            const Icon(Icons.output, color: AppColors.authGreen, size: 20),
                            const SizedBox(width: 6),
                            Text(
                              'Withdraw',
                              style: hnStyle(14, weight: FontWeight.w600, color: AppColors.authGreenDark),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: HnStatTile(
                    icon: Icons.calendar_month,
                    value: Fmt.compact(s.totalEarnings),
                    label: 'Total Earnings',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: HnStatTile(
                    icon: Icons.check_circle,
                    value: '$completed',
                    label: 'Completed Jobs',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: HnStatTile(
                    icon: Icons.star_rounded,
                    value: (user?.reviewCount ?? 0) == 0
                        ? 'New'
                        : user!.rating.toStringAsFixed(1),
                    label: 'Average Rating',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: HnStatTile(
                    icon: Icons.bar_chart,
                    value: Fmt.compact(s.thisMonth),
                    label: 'This Month',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            HnCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.show_chart, color: AppColors.authGreen),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Monthly Earnings',
                          style: hnStyle(17, weight: FontWeight.w700, color: Colors.black),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.authGreenMint,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text('Last 6 Months', style: hnStyle(12.5)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  EarningsBarChart(
                    values: [for (final m in s.monthly) m.$2],
                    labels: [for (final m in s.monthly) Fmt.month(m.$1.month)],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            HnCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HnSectionHeader(
                    icon: Icons.history,
                    title: 'Recent Transactions',
                    actionText: 'View All',
                    onAction: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const TransactionHistoryScreen(),
                      ),
                    ),
                  ),
                  if (!wallet.loaded)
                    const HnLoader()
                  else if (wallet.transactions.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        'Finish a job to see your first payment here.',
                        style: hnStyle(13.5, color: Colors.black54),
                      ),
                    )
                  else
                    for (final t in wallet.transactions.take(4))
                      TransactionTile(transaction: t, card: false),
                ],
              ),
            ),
            const SizedBox(height: 14),
            HnMintCard(
              child: Row(
                children: [
                  const Icon(Icons.emoji_events, color: AppColors.star, size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Keep up the great work!',
                          style: hnStyle(16, weight: FontWeight.w600, color: Colors.black),
                        ),
                        Text(
                          "You've earned ${Fmt.pkr(s.totalEarnings)} so far.",
                          style: hnStyle(13, color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Asks for an amount and a payout method, then saves a withdrawal
/// request as "Processing".
Future<void> showWithdrawSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (_) => const _WithdrawSheet(),
  );
}

class _WithdrawSheet extends StatefulWidget {
  const _WithdrawSheet();

  @override
  State<_WithdrawSheet> createState() => _WithdrawSheetState();
}

class _WithdrawSheetState extends State<_WithdrawSheet> {
  static const _methods = ['JazzCash', 'EasyPaisa', 'Bank Transfer'];
  final _amount = TextEditingController();
  final _account = TextEditingController();
  String _method = _methods.first;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _account.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_account.text.trim().isEmpty) {
      setState(() => _error = 'Enter the account title or number');
      return;
    }
    final vm = context.read<WalletViewModel>();
    final error = await vm.withdraw(
      int.tryParse(_amount.text.trim()) ?? 0,
      '$_method • ${_account.text.trim()}',
    );
    if (!mounted) return;
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.pop(context);
    showHnMessage(context, 'Withdrawal request sent');
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<WalletViewModel>();
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.authFieldBorder),
    );
    InputDecoration deco(String hint, IconData icon) => InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: AppColors.authSurface,
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.authGreen),
      ),
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Withdraw Money',
            style: hnStyle(20, weight: FontWeight.w700, color: Colors.black),
          ),
          Text(
            'Available: ${Fmt.pkr(vm.summary.balance)}',
            style: hnStyle(14, color: AppColors.authGreenDark),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _amount,
            keyboardType: TextInputType.number,
            decoration: deco('Amount (PKR)', Icons.payments_outlined),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final m in _methods)
                HnChoiceChip(
                  label: m,
                  selected: m == _method,
                  onTap: () => setState(() => _method = m),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _account,
            decoration: deco('Account title / number', Icons.badge_outlined),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                _error!,
                style: hnStyle(13, color: AppColors.statusRedFg),
              ),
            ),
          const SizedBox(height: 14),
          HnPrimaryButton(
            label: 'Request Withdrawal',
            icon: Icons.output,
            isLoading: vm.isSaving,
            onTap: _submit,
          ),
          const SizedBox(height: 6),
          Text(
            'Requests are paid out by the HireNear team within 2 working days.',
            textAlign: TextAlign.center,
            style: hnStyle(12, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}
