import 'package:flutter/material.dart';

import '../../../../common/Color.dart';
import '../model/activity_text.dart';

const activityCardBg = Color(0xFF101725);
const activityFieldBg = Color(0xFF090D13);
const activityBorder = Color(0xFF1E293B);
const activityBlue = Color(0xFF3B82F6);

IconData activitySectionIcon(String section) => switch (section) {
  'access' => Icons.login_rounded,
  'orders' => Icons.shopping_cart_rounded,
  'tools' => Icons.build_rounded,
  'partners' => Icons.handshake_rounded,
  'leads' => Icons.phone_in_talk_rounded,
  _ => Icons.account_balance_wallet_rounded,
};

Color activitySectionColor(String section) => switch (section) {
  'access' => AppColors.accentBlue,
  'orders' => AppColors.greenTextColor,
  'tools' => AppColors.accentViolet,
  'partners' => AppColors.primaryColor,
  'leads' => AppColors.golden,
  _ => AppColors.accentCoral,
};

class ActivityCard extends StatelessWidget {
  const ActivityCard({super.key, required this.child, this.border});

  final Widget child;
  final Color? border;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: activityCardBg,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: border ?? activityBorder),
    ),
    child: child,
  );
}

/// A few choices side by side, one of them on.
class ActivityChoice<T> extends StatelessWidget {
  const ActivityChoice({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: activityFieldBg,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: activityBorder),
    ),
    child: Row(
      children: [
        for (final MapEntry(:key, value: label) in options.entries)
          Expanded(
            child: Semantics(
              selected: key == value,
              button: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(9),
                onTap: () => onChanged(key),
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: key == value ? activityBlue : null,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: key == value
                          ? Colors.white
                          : AppColors.homeTextColor2,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

final _number = RegExp(r'[0-9০-৯](?:[0-9০-৯,]*[0-9০-৯])?');

/// A sentence with its numbers in bold color, red when something went wrong.
class ActivitySentence extends StatelessWidget {
  const ActivitySentence({
    super.key,
    required this.text,
    required this.isFailure,
    this.isZero = false,
  });

  final String text;
  final bool isFailure;
  final bool isZero;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: isZero ? AppColors.homeTextColor3 : AppColors.homeTextColor1,
      fontSize: 13.5,
      height: 1.45,
    );
    if (isZero) return Text(text, style: style);
    final spans = <TextSpan>[];
    text.splitMapJoin(
      _number,
      onMatch: (m) {
        spans.add(
          TextSpan(
            text: m[0],
            style: TextStyle(
              color: isFailure
                  ? AppColors.redTextColor
                  : AppColors.greenTextColor,
              fontWeight: FontWeight.w800,
            ),
          ),
        );
        return '';
      },
      onNonMatch: (rest) {
        spans.add(TextSpan(text: rest));
        return '';
      },
    );
    return Text.rich(TextSpan(children: spans), style: style);
  }
}

class ActivityRetry extends StatelessWidget {
  const ActivityRetry({
    super.key,
    required this.message,
    required this.text,
    required this.onRetry,
  });

  final String message;
  final ActivityText text;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.redTextColor, fontSize: 13),
          ),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: Text(text.pick('আবার চেষ্টা করুন', 'Try again')),
          ),
        ],
      ),
    ),
  );
}

const activityLoading = Padding(
  padding: EdgeInsets.symmetric(vertical: 32),
  child: Center(
    child: SizedBox(
      width: 24,
      height: 24,
      child: CircularProgressIndicator(strokeWidth: 2.2),
    ),
  ),
);
