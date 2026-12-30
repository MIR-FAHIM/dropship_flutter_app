import 'package:flutter/material.dart';

import '../../../../common/Color.dart';

/// The box around every homepage block.
class HomeCard extends StatelessWidget {
  const HomeCard({
    super.key,
    required this.child,
    this.accent,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;

  /// Tints the background and border.
  final Color? accent;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 14),
    padding: padding,
    decoration: BoxDecoration(
      color: accent == null
          ? const Color(0xFF101725)
          : Color.alphaBlend(
              accent!.withValues(alpha: 0.09),
              const Color(0xFF101725),
            ),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: accent?.withValues(alpha: 0.32) ?? const Color(0xFF1E293B),
      ),
    ),
    child: child,
  );
}

class HomeCardTitle extends StatelessWidget {
  const HomeCardTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: AppColors.homeTextColor1,
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
              height: 1.35,
            ),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

class HomeSmallButton extends StatelessWidget {
  const HomeSmallButton(this.label, {super.key, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    style: TextButton.styleFrom(
      foregroundColor: AppColors.primaryColor,
      backgroundColor: AppColors.primaryColor.withValues(alpha: 0.12),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      visualDensity: VisualDensity.compact,
    ),
    child: Text(
      label,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
    ),
  );
}

/// Grey bars while a block loads.
class HomeLoadingRows extends StatelessWidget {
  const HomeLoadingRows({super.key, this.count = 3, this.height = 48});

  final int count;
  final double height;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < count; i++)
        Container(
          height: height,
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
    ],
  );
}

class HomeText extends StatelessWidget {
  const HomeText(this.text, {super.key, this.color, this.size = 13});

  final String text;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      color: color ?? AppColors.homeTextColor2,
      fontSize: size,
      height: 1.5,
      fontWeight: FontWeight.w400,
    ),
  );
}
