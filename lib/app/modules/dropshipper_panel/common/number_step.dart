import 'package:flutter/material.dart';

import '../../../common/Color.dart';
import '../home_dropshipper/view/home_card.dart';
import 'bangla.dart';

/// One step of "how to": a number, a title and what to do.
class NumberStep extends StatelessWidget {
  const NumberStep(this.number, this.title, {super.key, this.text, this.child});

  final int number;
  final String title;
  final String? text;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: AppColors.primaryColor.withValues(alpha: 0.18),
          child: Text(
            banglaDigits(number),
            style: TextStyle(
              color: AppColors.primaryColor,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 4,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: AppColors.homeTextColor1,
                  fontSize: 14,
                  height: 1.45,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (text != null) HomeText(text!, size: 12.5),
              ?child,
            ],
          ),
        ),
      ],
    ),
  );
}
