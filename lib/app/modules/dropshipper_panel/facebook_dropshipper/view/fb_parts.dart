import 'package:flutter/material.dart';

import '../../products_dropshipper/view/widgets/product_parts.dart';

const fbBlue = Color(0xFF1877F2);

/// The picture of a page, or its first letter.
class FbAvatar extends StatelessWidget {
  const FbAvatar(this.picture, this.name, {super.key, this.size = 44});

  final String picture;
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) => ClipOval(
    child: SizedBox.square(
      dimension: size,
      child: picture.isEmpty
          ? ColoredBox(
              color: fbBlue,
              child: Center(
                child: Text(
                  name.isEmpty ? 'F' : name.characters.first.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            )
          : ProductPhoto(picture, width: size),
    ),
  );
}

/// The blue button for everything that goes to Facebook.
class FbButton extends StatelessWidget {
  const FbButton(
    this.label, {
    super.key,
    required this.onTap,
    this.loading = false,
    this.icon = Icons.facebook_rounded,
  });

  final String label;
  final VoidCallback? onTap;
  final bool loading;
  final IconData icon;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: loading ? null : onTap,
    style: FilledButton.styleFrom(
      backgroundColor: fbBlue,
      foregroundColor: Colors.white,
      disabledBackgroundColor: fbBlue.withValues(alpha: 0.35),
      disabledForegroundColor: Colors.white70,
      minimumSize: const Size.fromHeight(48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 8,
      children: [
        if (loading)
          const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          )
        else
          Icon(icon, size: 20),
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}
