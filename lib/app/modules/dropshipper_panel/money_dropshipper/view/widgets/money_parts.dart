import 'package:flutter/material.dart';

import '../../../../../common/Color.dart';
import '../../../common/money_boxes.dart';
import '../../../home_dropshipper/view/home_card.dart';
import '../../../products_dropshipper/model/product.dart' show taka;
import '../../model/wallet.dart';

/// What can be withdrawn, and the rest of the wallet.
class WalletCard extends StatelessWidget {
  const WalletCard(this.wallet, {super.key, this.showTotals = false});

  final Wallet? wallet;

  /// Also all money in and out so far.
  final bool showTotals;

  @override
  Widget build(BuildContext context) {
    final wallet = this.wallet;
    return HomeCard(
      accent: AppColors.greenTextColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HomeText('উইথড্রযোগ্য ব্যালেন্স'),
          Text(
            wallet == null ? '…' : taka(wallet.available),
            style: TextStyle(
              color: AppColors.greenTextColor,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          MoneyBoxes([
            ('পেন্ডিং সংরক্ষিত', wallet?.reserved, AppColors.golden),
            ('মোট ব্যালেন্স', wallet?.balance, AppColors.homeTextColor1),
          ]),
          if (showTotals) ...[
            const SizedBox(height: 6),
            MoneyBoxes([
              ('সর্বমোট আয়', wallet?.credit, AppColors.greenTextColor),
              ('সর্বমোট খরচ ও উইথড্র', wallet?.debit, AppColors.redTextColor),
            ]),
          ],
          if (wallet != null && wallet.hireLocked > 0) ...[
            const SizedBox(height: 8),
            HomeText('অ্যাড জবের জন্য লক: ${taka(wallet.hireLocked)}'),
          ],
        ],
      ),
    );
  }
}

/// One line of a money list: what, how much, and more [below].
class MoneyRow extends StatelessWidget {
  const MoneyRow({
    super.key,
    required this.title,
    required this.amount,
    this.color,
    this.lines = const [],
    this.tags = const [],
    this.below,
    this.onTap,
  });

  final String title;
  final String amount;
  final Color? color;

  /// Small grey texts; empty ones are left out.
  final List<String> lines;
  final List<Widget> tags;
  final Widget? below;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => HomeCard(
    padding: EdgeInsets.zero,
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: AppColors.homeTextColor1,
                        fontSize: 13.5,
                        height: 1.4,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    amount,
                    style: TextStyle(
                      color: color ?? AppColors.homeTextColor1,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              for (final line in lines)
                if (line.isNotEmpty)
                  HomeText(line, size: 12, color: AppColors.homeTextColor3),
              if (tags.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(spacing: 6, runSpacing: 6, children: tags),
              ],
              ?below,
            ],
          ),
        ),
      ),
    ),
  );
}
