import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/utils/formatters.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/wallet/domain/entities/wallet_transaction.dart';

/// One row in the earnings / transaction lists.
class TransactionTile extends StatelessWidget {
  final WalletTransaction transaction;
  final bool card;

  const TransactionTile({
    super.key,
    required this.transaction,
    this.card = true,
  });

  @override
  Widget build(BuildContext context) {
    final t = transaction;
    final (icon, bg, fg) = switch (t.type) {
      WalletTransaction.typeWithdrawal => (
        Icons.account_balance,
        AppColors.statusBlueBg,
        AppColors.infoBlue,
      ),
      WalletTransaction.typeBonus => (
        Icons.card_giftcard,
        AppColors.statusPendingBg,
        AppColors.statusPendingFg,
      ),
      _ => (Icons.account_balance_wallet, AppColors.authGreenMint, AppColors.authGreen),
    };
    final processing = t.status == WalletTransaction.statusProcessing;
    final row = Row(
      children: [
        HnIconCircle(icon: icon, size: card ? 54 : 42, background: bg, color: fg),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t.title,
                style: hnStyle(card ? 16 : 14.5, weight: FontWeight.w600, color: Colors.black),
              ),
              Text(t.subtitle, style: hnStyle(12.5, color: Colors.black54)),
              if (card)
                Text(
                  '${Fmt.date(t.createdAt)} • ${Fmt.time(t.createdAt)}',
                  style: hnStyle(12.5, color: Colors.black54),
                ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${t.isIncome ? '+' : '-'} ${Fmt.pkr(t.amount)}',
              style: hnStyle(
                card ? 15.5 : 14,
                weight: FontWeight.w700,
                color: t.isIncome ? AppColors.authGreenDark : AppColors.statusRedFg,
              ),
            ),
            const SizedBox(height: 4),
            if (card)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: processing
                      ? AppColors.statusPendingBg
                      : AppColors.authGreenMint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  processing ? 'Processing' : 'Completed',
                  style: hnStyle(
                    12,
                    weight: FontWeight.w600,
                    color: processing
                        ? AppColors.statusPendingFg
                        : AppColors.authGreenDark,
                  ),
                ),
              )
            else
              Text(
                Fmt.dateTime(t.createdAt),
                style: hnStyle(11.5, color: Colors.black54),
              ),
          ],
        ),
      ],
    );
    return card
        ? HnCard(margin: const EdgeInsets.only(bottom: 10), child: row)
        : Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: row);
  }
}
