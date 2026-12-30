import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/page_contents.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../products_dropshipper/model/product.dart' show taka;
import '../../products_dropshipper/view/product_details_sections.dart'
    show ProductFold;
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/checkout_controller.dart';
import '../model/order_math.dart';
import 'cart_view.dart';
import 'widgets/advance_card.dart';
import 'widgets/customer_fields.dart';
import 'widgets/order_parts.dart';
import 'widgets/order_steps.dart';

/// The last look before an order is placed, and what came of it.
class CheckoutView extends GetView<CheckoutController> {
  const CheckoutView({super.key, required this.quick});

  final bool quick;

  @override
  Widget build(BuildContext context) => Obx(() {
    final order = controller.placed.value;
    if (order != null) return _Placed(order);
    if (quick && controller.quick.item.value == null) {
      return ProductMessage(
        'অর্ডারের তথ্য নেই। পণ্য বেছে আবার শুরু করুন।',
        action: 'পণ্য দেখুন',
        onRetry: () => controller.root.open(DropshipperPaths.products),
      );
    }
    if (!quick && controller.cart.items.isEmpty) {
      return CartEmpty(controller.cart);
    }
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            key: PageStorageKey('checkout-$quick'),
            padding: const EdgeInsets.all(12),
            child: PageContents(
              child: Column(
                children: [
                  if (quick) ...const [
                    _QuickProduct(),
                    _QuickCustomer(),
                  ] else ...const [_CartItems(), _CartCustomer()],
                  _Sums(quick: quick),
                  const AdvanceCard(choose: true),
                  const HomeCard(
                    padding: EdgeInsets.zero,
                    child: ProductFold(
                      title: 'অর্ডার দেওয়ার পর কী হবে?',
                      child: OrderSteps(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        OrderBottomBar(
          problem: controller.problem.value,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (controller.unsure.value) ...[
                AuthOutlineButton(
                  label: 'অর্ডার তালিকা দেখুন',
                  icon: Icons.receipt_long_outlined,
                  onTap: () => controller.root.open(DropshipperPaths.orders),
                ),
                const SizedBox(height: 8),
              ],
              AuthButton(
                label: 'অর্ডার নিশ্চিত করুন',
                icon: Icons.check_circle_outline_rounded,
                loading: controller.placing.value,
                loadingLabel: 'অর্ডার জমা হচ্ছে…',
                onTap: controller.place,
              ),
            ],
          ),
        ),
      ],
    );
  });
}

class _QuickProduct extends GetView<CheckoutController> {
  const _QuickProduct();

  @override
  Widget build(BuildContext context) => Obx(() {
    final quick = controller.quick;
    final product = quick.item.value;
    if (product == null) return const SizedBox.shrink();
    return HomeCard(
      child: OrderProduct(
        product,
        note: quick.variantLabel,
        below: HomeText('${quick.qty.value} পিস × ${taka(product.price)}'),
      ),
    );
  });
}

class _QuickCustomer extends GetView<CheckoutController> {
  const _QuickCustomer();

  @override
  Widget build(BuildContext context) {
    final customer = controller.quick.customer;
    return HomeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HomeCardTitle(
            'কাস্টমার',
            trailing: HomeSmallButton(
              'তথ্য পরিবর্তন',
              onTap: controller.editQuick,
            ),
          ),
          Text(
            customer.name,
            style: TextStyle(
              color: AppColors.homeTextColor1,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          HomeText(customer.phone ?? ''),
          HomeText(customer.address),
          HomeText(
            '${customer.division.name} › ${customer.district.name} › '
            '${customer.thana.name}',
            size: 12,
            color: AppColors.homeTextColor3,
          ),
          if (customer.note.isNotEmpty)
            HomeText('নোট: ${customer.note}', color: AppColors.golden),
        ],
      ),
    );
  }
}

class _CartItems extends GetView<CheckoutController> {
  const _CartItems();

  @override
  Widget build(BuildContext context) => HomeCard(
    child: Obx(
      () => Column(
        children: [
          HomeCardTitle('পণ্য (${controller.cart.items.length})'),
          for (final (index, item) in controller.cart.items.indexed) ...[
            if (index > 0) const Divider(color: Color(0xFF1E293B)),
            CartItemRow(item, page: 'checkout'),
          ],
        ],
      ),
    ),
  );
}

class _CartCustomer extends GetView<CheckoutController> {
  const _CartCustomer();

  @override
  Widget build(BuildContext context) => HomeCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const HomeCardTitle('কাস্টমারের তথ্য'),
        CustomerFields(controller.cartCustomer),
      ],
    ),
  );
}

class _Sums extends GetView<CheckoutController> {
  const _Sums({required this.quick});

  final bool quick;

  @override
  Widget build(BuildContext context) => HomeCard(
    child: Obx(() {
      final charge = controller.customer.charge.value;
      final delivery = charge == null ? 'জেলা নির্বাচন করুন' : taka(charge);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HomeCardTitle(
            'হিসাব',
            trailing: HomeText(
              'ক্যাশ অন ডেলিভারি',
              size: 12,
              color: AppColors.homeTextColor3,
            ),
          ),
          if (quick) ...[
            OrderLine('− প্রোডাক্ট খরচ', taka(controller.quick.cost)),
            OrderLine('− ডেলিভারি চার্জ', delivery),
            OrderLine('− ১% COD ফি', taka(controller.quick.math.codFee)),
          ] else ...[
            OrderLine('পণ্যের বিক্রয়মূল্য', taka(controller.cart.subtotal)),
            OrderLine('+ ডেলিভারি চার্জ', delivery),
            OrderLine('আপনার কেনা দাম', taka(controller.cart.cost)),
          ],
          const Divider(color: Color(0xFF1E293B)),
          OrderLine(
            'কাস্টমার মোট দেবেন (COD)',
            charge == null ? '—' : taka(controller.total),
            isTotal: true,
          ),
          OrderLine(
            'আপনার সম্ভাব্য লাভ',
            signedTaka(controller.profit),
            isTotal: true,
            color: AppColors.greenTextColor,
          ),
          HomeText(
            'কুরিয়ার: Carrybee · ২–৪ কার্যদিবস',
            size: 12,
            color: AppColors.homeTextColor3,
          ),
        ],
      );
    }),
  );
}

class _Placed extends GetView<CheckoutController> {
  const _Placed(this.order);

  final PlacedOrder order;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(12),
    child: Column(
      children: [
        HomeCard(
          accent: AppColors.greenTextColor,
          child: Column(
            children: [
              Icon(
                Icons.check_circle_rounded,
                size: 56,
                color: AppColors.greenTextColor,
              ),
              const SizedBox(height: 10),
              Text(
                'অর্ডার জমা হয়েছে',
                style: TextStyle(
                  color: AppColors.homeTextColor1,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const HomeText('এখন অ্যাডমিন যাচাই করবেন।'),
              const SizedBox(height: 10),
              OrderLine('অর্ডার নম্বর', order.number),
              OrderLine('কাস্টমার মোট দেবেন', taka(order.total)),
            ],
          ),
        ),
        if (order.advance > 0)
          AuthBanner(
            order.advancePaid
                ? 'ওয়ালেট থেকে ${taka(order.advance)} রিলায়েবিলিটি ব্যালেন্স '
                      'হিসেবে জমা রাখা হয়েছে।'
                : 'রিলায়েবিলিটি ব্যালেন্স ${taka(order.advance)} ২৪ ঘণ্টার '
                      'মধ্যে অর্ডারের পেজ থেকে দিন।',
            tone: order.advancePaid ? AuthTone.success : AuthTone.warning,
          ),
        const HomeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [HomeCardTitle('এরপর কী হবে?'), OrderSteps()],
          ),
        ),
        AuthButton(
          label: 'অর্ডারের বিস্তারিত দেখুন',
          // Through the list, so that Back goes there and not to this form.
          onTap: () => controller.root
            ..open(DropshipperPaths.orders)
            ..open(DropshipperPaths.order(order.id)),
        ),
        const SizedBox(height: 10),
        AuthOutlineButton(
          label: 'আরও পণ্য দেখুন',
          onTap: () => controller.root.open(DropshipperPaths.products),
        ),
      ],
    ),
  );
}
