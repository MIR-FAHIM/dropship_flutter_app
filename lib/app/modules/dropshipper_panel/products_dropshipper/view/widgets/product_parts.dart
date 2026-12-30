import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../common/Color.dart';
import '../../../home_dropshipper/view/home_card.dart';
import '../../controller/favourites_controller.dart';
import '../../model/product.dart';

/// A product photo, or a grey box when there is none.
class ProductPhoto extends StatelessWidget {
  const ProductPhoto(
    this.url, {
    super.key,
    this.width = 200,
    this.fit = BoxFit.cover,
  });

  final String? url;

  /// About how wide it is shown, so a big photo is not decoded in full.
  final double width;
  final BoxFit fit;

  static const _empty = ColoredBox(
    color: Color(0xFF1A2333),
    child: Center(
      child: Icon(Icons.image_outlined, color: Color(0xFF475569), size: 30),
    ),
  );

  @override
  Widget build(BuildContext context) => url == null
      ? _empty
      : Image.network(
          url!,
          fit: fit,
          cacheWidth: (width * MediaQuery.devicePixelRatioOf(context)).round(),
          errorBuilder: (_, _, _) => _empty,
          loadingBuilder: (_, child, progress) =>
              progress == null ? child : _empty,
        );
}

class ProductStarBadge extends StatelessWidget {
  const ProductStarBadge(this.star, {super.key});

  final int star;

  @override
  Widget build(BuildContext context) => ProductBadge(
    star == 1 ? '৳ লো-বাজেট' : '$star',
    icon: star == 1 ? null : Icons.star_rounded,
    background: star == 1 ? const Color(0xFF9F1239) : const Color(0xFFFBBF24),
    color: star == 1 ? Colors.white : const Color(0xFF451A03),
  );
}

class ProductBadge extends StatelessWidget {
  const ProductBadge(
    this.text, {
    super.key,
    required this.background,
    this.color = Colors.white,
    this.icon,
  });

  final String text;
  final Color background;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          text,
          style: TextStyle(
            color: color,
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        if (icon != null) Icon(icon, size: 12, color: color),
      ],
    ),
  );
}

class FavouriteButton extends GetView<FavouritesController> {
  const FavouriteButton(this.product, {super.key});

  final Product product;

  @override
  Widget build(BuildContext context) => Obx(() {
    final on = controller.has(product.id);
    return IconButton(
      tooltip: on ? 'Remove from favourites' : 'Add to favourites',
      visualDensity: VisualDensity.compact,
      style: IconButton.styleFrom(backgroundColor: const Color(0xCC0B111C)),
      onPressed: () => controller.toggle(product),
      icon: Icon(
        on ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        size: 19,
        color: on ? const Color(0xFFFB7185) : Colors.white,
      ),
    );
  });
}

/// One choice of a filter row.
class ProductChip extends StatelessWidget {
  const ProductChip(
    this.label, {
    super.key,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;

  /// Null when it can not be chosen.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    label: Text(label),
    selected: selected,
    onSelected: onTap == null ? null : (_) => onTap!(),
    showCheckmark: false,
    visualDensity: VisualDensity.compact,
    backgroundColor: const Color(0xFF101725),
    disabledColor: const Color(0xFF0B111C),
    selectedColor: const Color(0xFF134E4A),
    side: BorderSide(
      color: selected ? AppColors.primaryColor : const Color(0xFF1E293B),
    ),
    labelStyle: TextStyle(
      color: onTap == null
          ? const Color(0xFF7C8BA1)
          : selected
          ? AppColors.homeTextColor1
          : AppColors.homeTextColor2,
      fontSize: 12.5,
      fontWeight: FontWeight.w600,
    ),
  );
}

/// Nothing to show, or loading failed ([onRetry]).
class ProductMessage extends StatelessWidget {
  const ProductMessage(this.text, {super.key, this.onRetry, this.action});

  final String text;
  final VoidCallback? onRetry;
  final String? action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 40,
            color: AppColors.homeTextColor3,
          ),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.homeTextColor2,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 10),
            HomeSmallButton(action ?? 'আবার চেষ্টা করুন', onTap: onRetry!),
          ],
        ],
      ),
    ),
  );
}
