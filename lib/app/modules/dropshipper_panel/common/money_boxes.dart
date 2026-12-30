import 'package:flutter/material.dart';

import '../../../common/Color.dart';
import '../home_dropshipper/view/home_card.dart';
import '../products_dropshipper/model/product.dart' show taka;

/// Amounts side by side. A null amount is not known yet.
class MoneyBoxes extends StatelessWidget {
  const MoneyBoxes(this.boxes, {super.key, this.format = taka});

  final List<(String label, num? amount, Color color)> boxes;

  /// How a number is written; [taka] for money.
  final String Function(num value) format;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 6,
    children: [
      for (final (label, amount, color) in boxes)
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF0B111C),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                HomeText(label, size: 11, color: AppColors.homeTextColor3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    amount == null ? '…' : format(amount),
                    style: TextStyle(
                      color: color,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  );
}
