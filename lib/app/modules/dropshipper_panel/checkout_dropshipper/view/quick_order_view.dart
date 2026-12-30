import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../common/page_contents.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../products_dropshipper/model/product.dart' show taka;
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/checkout_controller.dart';
import '../controller/quick_order_controller.dart';
import '../model/order_math.dart';
import 'widgets/advance_card.dart';
import 'widgets/customer_fields.dart';
import 'widgets/order_parts.dart';

/// Step 1: one product, its customer and the price.
class QuickOrderView extends GetView<QuickOrderController> {
  const QuickOrderView({super.key});

  @override
  Widget build(BuildContext context) => Obx(() {
    final product = controller.item.value;
    if (product == null) {
      final details = controller.details;
      return details.loading.value
          ? const Padding(
              padding: EdgeInsets.all(14),
              child: HomeLoadingRows(count: 4, height: 130),
            )
          : ProductMessage(details.problem.value, onRetry: details.load);
    }
    final checkout = Get.find<CheckoutController>();
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            key: PageStorageKey('quick-order-${product.id}'),
            padding: const EdgeInsets.all(12),
            child: PageContents(
              child: Column(
                children: [
                  HomeCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        OrderProduct(
                          product,
                          note: 'কেনা দাম ${taka(product.price)}',
                        ),
                        const SizedBox(height: 14),
                        ChoiceFields(controller),
                      ],
                    ),
                  ),
                  HomeCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const HomeCardTitle('কাস্টমারের তথ্য'),
                        CustomerFields(controller.customer),
                      ],
                    ),
                  ),
                  const _Money(),
                  const AdvanceCard(),
                ],
              ),
            ),
          ),
        ),
        OrderBottomBar(
          problem: controller.problem.value,
          child: AuthButton(
            label: 'পরের ধাপ',
            onTap: () => controller.next(
              needsAdvance: checkout.advance.value?.isNeeded ?? false,
            ),
          ),
        ),
      ],
    );
  });
}

class _Money extends GetView<QuickOrderController> {
  const _Money();

  @override
  Widget build(BuildContext context) => HomeCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const HomeCardTitle('কাস্টমার মোট কত দেবেন?'),
        TextField(
          key: const ValueKey('collection'),
          controller: controller.collectionField,
          onChanged: controller.typeCollection,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: moneyInput,
          style: authInputStyle.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
          decoration: authDecoration(
            hint: 'যেমন: 1200',
            icon: Icons.payments_outlined,
            helper:
                'কুরিয়ার কাস্টমারের কাছ থেকে এই টাকা নেবে। ডেলিভারি চার্জ ও ১% '
                'COD ফি-সহ মোট টাকা লিখুন।',
          ),
        ),
        const SizedBox(height: 12),
        Obx(() {
          final math = controller.math;
          final charge = controller.customer.charge.value;
          final loss = charge != null && math.profit < 0;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OrderLine('কাস্টমারের কাছ থেকে সংগ্রহ', taka(math.collection)),
              OrderLine('− প্রোডাক্ট খরচ', taka(math.cost)),
              OrderLine(
                '− ডেলিভারি চার্জ',
                charge == null ? 'আগে জেলা দিন' : taka(charge),
              ),
              OrderLine('− ১% COD ফি', taka(math.codFee)),
              const Divider(color: Color(0xFF1E293B)),
              OrderLine(
                'সম্ভাব্য লাভ',
                charge == null ? '—' : signedTaka(math.profit),
                isTotal: true,
                color: loss ? AppColors.redTextColor : AppColors.greenTextColor,
              ),
              if (loss)
                HomeText(
                  'টাকার পরিমাণ খুবই কম। এই দামে আপনার ক্ষতি হবে।',
                  color: AppColors.redTextColor,
                ),
            ],
          );
        }),
      ],
    ),
  );
}
