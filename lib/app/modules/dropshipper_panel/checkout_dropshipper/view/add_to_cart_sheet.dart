import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../products_dropshipper/model/product.dart';
import '../controller/add_to_cart_controller.dart';
import '../model/order_math.dart';
import 'widgets/order_parts.dart';

/// [picked] are the variants already chosen on the page.
Future<void> showAddToCart(
  BuildContext context,
  Product product,
  Map<String, int> picked,
) {
  Get.find<AddToCartController>().start(product, picked);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF0E1521),
    builder: (_) => const _AddToCartSheet(),
  );
}

class _AddToCartSheet extends GetView<AddToCartController> {
  const _AddToCartSheet();

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Obx(() {
          final product = controller.item.value!;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OrderProduct(product, note: 'কেনা দাম ${taka(product.price)}'),
              const SizedBox(height: 14),
              ChoiceFields(controller),
              const SizedBox(height: 14),
              const AuthLabel('আপনার বিক্রয়মূল্য', note: 'প্রতিটির দাম'),
              TextField(
                controller: controller.priceField,
                onChanged: controller.typePrice,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: moneyInput,
                style: authInputStyle,
                decoration: authDecoration(
                  icon: Icons.sell_outlined,
                  error: controller.problem.value.isEmpty
                      ? null
                      : controller.problem.value,
                ),
              ),
              OrderLine(
                'আপনার লাভ',
                signedTaka(controller.profit),
                isTotal: true,
                color: controller.profit < 0
                    ? AppColors.redTextColor
                    : AppColors.greenTextColor,
              ),
              const SizedBox(height: 8),
              AuthButton(
                label: 'কার্টে যোগ করুন',
                icon: Icons.add_shopping_cart_rounded,
                loading: controller.adding.value,
                loadingLabel: 'যোগ হচ্ছে…',
                onTap: () async {
                  final done = await controller.submit();
                  if (done && context.mounted) Navigator.pop(context);
                },
              ),
            ],
          );
        }),
      ),
    ),
  );
}
