import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/utils/formatters.dart';
import 'package:hire_near_fyp/core/widgets/hn_background.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/wallet/presentation/viewmodels/wallet_view_model.dart';
import 'package:hire_near_fyp/features/wallet/presentation/widgets/transaction_tile.dart';
import 'package:provider/provider.dart';

/// Every transaction, filterable by type.
class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  TransactionFilter _filter = TransactionFilter.all;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<WalletViewModel>();
    final list = vm.filtered(_filter);

    return Scaffold(
      body: HnBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    HnCircleButton(
                      icon: Icons.arrow_back_ios_new,
                      size: 44,
                      onTap: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Text(
                        'Transaction History',
                        textAlign: TextAlign.center,
                        style: hnStyle(21, weight: FontWeight.w700, color: Colors.black),
                      ),
                    ),
                    const SizedBox(width: 44),
                  ],
                ),
              ),
              SizedBox(
                height: 60,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  children: [
                    for (final f in TransactionFilter.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: HnChoiceChip(
                          label: f.label,
                          selected: f == _filter,
                          onTap: () => setState(() => _filter = f),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: list.isEmpty
                    ? const SingleChildScrollView(
                        child: HnEmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: 'No transactions',
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                        itemCount: list.length,
                        itemBuilder: (_, i) =>
                            TransactionTile(transaction: list[i]),
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: HnMintCard(
                  child: Row(
                    children: [
                      const Icon(Icons.bar_chart, color: AppColors.authGreen, size: 40),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Earnings (This Year)',
                            style: hnStyle(14, color: Colors.black87),
                          ),
                          Text(
                            Fmt.pkr(vm.thisYearEarnings),
                            style: hnStyle(24, weight: FontWeight.w800, color: Colors.black),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
