import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../../common/Color.dart';
import '../../../home_dropshipper/view/home_card.dart';
import '../../../products_dropshipper/model/product.dart';
import '../../../products_dropshipper/view/widgets/product_parts.dart';
import '../../controller/product_choice.dart';

/// Only digits and one dot, for an amount of money.
final moneyInput = [
  FilteringTextInputFormatter.allow(RegExp(r'^\d{0,7}\.?\d{0,2}')),
];

/// The bar with the main button, always in sight. [problem] is what stops it.
class OrderBottomBar extends StatelessWidget {
  const OrderBottomBar({super.key, required this.child, this.problem = ''});

  final Widget child;
  final String problem;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
    decoration: const BoxDecoration(
      color: Color(0xFF0E1521),
      border: Border(top: BorderSide(color: Color(0xFF1E293B))),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (problem.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Semantics(
              liveRegion: true,
              child: HomeText(problem, color: AppColors.redTextColor),
            ),
          ),
        child,
      ],
    ),
  );
}

/// "Name ........ ৳120"
class OrderLine extends StatelessWidget {
  const OrderLine(
    this.label,
    this.value, {
    super.key,
    this.color,
    this.isTotal = false,
  });

  final String label;
  final String value;
  final Color? color;
  final bool isTotal;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: LayoutBuilder(
      builder: (_, box) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: isTotal
                    ? AppColors.homeTextColor1
                    : AppColors.homeTextColor2,
                fontSize: isTotal ? 14.5 : 13,
                fontWeight: isTotal ? FontWeight.w800 : FontWeight.w400,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // A long value or large text goes to the next line.
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: box.maxWidth * 0.65),
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: color ?? AppColors.homeTextColor1,
                fontSize: isTotal ? 18 : 13.5,
                fontWeight: isTotal ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Photo, name, SKU and what is given in [note].
class OrderProduct extends StatelessWidget {
  const OrderProduct(this.product, {super.key, this.note = '', this.below});

  final Product product;
  final String note;
  final Widget? below;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox.square(
          dimension: 60,
          child: ProductPhoto(product.image, width: 60),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              product.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.homeTextColor1,
                fontSize: 14,
                height: 1.35,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (product.sku.isNotEmpty)
              HomeText(
                'SKU: ${product.sku}',
                size: 11.5,
                color: AppColors.homeTextColor3,
              ),
            if (note.isNotEmpty)
              HomeText(note, size: 12, color: AppColors.accentBlue),
            ?below,
          ],
        ),
      ),
    ],
  );
}

class QtyStepper extends StatelessWidget {
  const QtyStepper({
    super.key,
    required this.qty,
    required this.onChange,
    this.busy = false,
  });

  final int qty;

  /// Gets -1 or 1.
  final void Function(int by) onChange;
  final bool busy;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      _button(Icons.remove_rounded, 'কমান', -1, qty > 1),
      SizedBox(
        width: 40,
        child: Text(
          '$qty',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.homeTextColor1,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      _button(Icons.add_rounded, 'বাড়ান', 1, true),
    ],
  );

  Widget _button(IconData icon, String tooltip, int by, bool on) => IconButton(
    tooltip: tooltip,
    onPressed: on && !busy ? () => onChange(by) : null,
    style: IconButton.styleFrom(
      backgroundColor: const Color(0xFF1A2333),
      disabledBackgroundColor: const Color(0xFF0B111C),
      foregroundColor: AppColors.homeTextColor1,
      disabledForegroundColor: const Color(0xFF475569),
    ),
    icon: Icon(icon, size: 18),
  );
}

/// Variant and quantity of the product that is being ordered.
class ChoiceFields extends StatelessWidget {
  const ChoiceFields(this.choice, {super.key});

  final ProductChoice choice;

  @override
  Widget build(BuildContext context) => Obx(() {
    final product = choice.item.value;
    if (product == null) return const SizedBox.shrink();
    final stock = product.stock;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final MapEntry(key: group, value: items)
            in product.variants.entries) ...[
          HomeText(group, color: AppColors.homeTextColor1),
          Wrap(
            spacing: 6,
            children: [
              for (final item in items)
                ProductChip(
                  item.stock > 0 ? item.label : '${item.label} (শেষ)',
                  selected: choice.chosen[group] == item.id,
                  onTap: item.stock > 0
                      ? () => choice.choose(group, item)
                      : null,
                ),
            ],
          ),
          const SizedBox(height: 6),
        ],
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HomeText('পরিমাণ', color: AppColors.homeTextColor1),
                  HomeText(
                    'মোট কেনা দাম: ${taka(choice.cost)}',
                    size: 12,
                    color: AppColors.homeTextColor3,
                  ),
                ],
              ),
            ),
            QtyStepper(qty: choice.qty.value, onChange: choice.changeQty),
          ],
        ),
        if (stock != null && choice.qty.value > stock)
          HomeText(
            stock > 0
                ? 'স্টকে আছে ${plainNumber(stock)} টি। বেশি অর্ডার দিলে দেরি '
                      'হতে পারে।'
                : 'পণ্যটি এখন স্টকে নেই। অর্ডারের আগে সাপোর্টে জেনে নিন।',
            size: 12,
            color: AppColors.golden,
          ),
      ],
    );
  });
}
