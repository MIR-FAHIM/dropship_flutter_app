import 'package:flutter/material.dart';

import '../../../../../common/Color.dart';
import '../../../common/bangla.dart';
import '../../../home_dropshipper/view/home_card.dart';
import '../../../products_dropshipper/view/widgets/photo_viewer.dart';
import '../../../products_dropshipper/view/widgets/product_parts.dart';
import '../../model/ad_expert.dart';

class ExpertStars extends StatelessWidget {
  const ExpertStars(this.stats, {super.key});

  final ExpertStats stats;

  @override
  Widget build(BuildContext context) => HomeText(
    stats.rating == null
        ? 'নতুন'
        : '⭐ ${banglaDigits(stats.rating!.toStringAsFixed(1))} '
              '(${banglaDigits(stats.reviews)})',
    size: 12,
    color: AppColors.golden,
  );
}

/// A name on the left, an amount on the right.
class AmountLine extends StatelessWidget {
  const AmountLine(this.name, this.value, {super.key, this.strong = false});

  final String name;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: strong ? AppColors.homeTextColor1 : AppColors.homeTextColor2,
      fontSize: strong ? 14.5 : 13,
      height: 1.5,
      fontWeight: strong ? FontWeight.w800 : FontWeight.w400,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Expanded(child: Text(name, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}

/// A darker box inside a card.
class ExpertBox extends StatelessWidget {
  const ExpertBox({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFF0B111C),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFF1E293B)),
    ),
    child: child,
  );
}

class EstimateBox extends StatelessWidget {
  const EstimateBox(
    this.estimate, {
    super.key,
    this.title = 'আনুমানিক মোট খরচ',
  });

  final HireEstimate estimate;
  final String title;

  @override
  Widget build(BuildContext context) => ExpertBox(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeText(title, size: 12, color: AppColors.primaryColor),
        AmountLine(
          'অ্যাড খরচ (${banglaUsd(estimate.usd)})',
          exactTaka(estimate.ads),
        ),
        AmountLine('সার্ভিস চার্জ', exactTaka(estimate.fee)),
        AmountLine('মোট', exactTaka(estimate.total), strong: true),
      ],
    ),
  );
}

class PriceBox extends StatelessWidget {
  const PriceBox(this.price, {super.key});

  final ExpertPrice price;

  @override
  Widget build(BuildContext context) => ExpertBox(
    child: Column(
      children: [
        AmountLine(
          'ডলার রেট',
          '${exactTaka(price.dollarRate)} / \$১',
          strong: true,
        ),
        if (price.isFlat || price.slabs.isEmpty)
          AmountLine('সার্ভিস চার্জ', exactTaka(price.fee), strong: true)
        else ...[
          const AmountLine('সার্ভিস চার্জ (অ্যাড খরচ অনুযায়ী)', ''),
          for (var i = 0; i < price.slabs.length; i++)
            AmountLine(price.range(i), exactTaka(price.slabs[i].fee)),
        ],
      ],
    ),
  );
}

/// A photo that opens on the whole screen.
class ZoomPhoto extends StatelessWidget {
  const ZoomPhoto(
    this.url, {
    super.key,
    required this.label,
    this.ratio = 16 / 9,
    this.width = 400,
  });

  final String url;
  final String label;
  final double ratio;
  final double width;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: GestureDetector(
      onTap: () => showProductPhotos(context, [url], 0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: AspectRatio(
          aspectRatio: ratio,
          child: ProductPhoto(url, width: width),
        ),
      ),
    ),
  );
}
