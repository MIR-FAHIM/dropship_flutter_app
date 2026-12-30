import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/page_contents.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../products_dropshipper/model/product.dart' show taka;
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/cart_controller.dart';
import '../model/cart_item.dart';
import '../model/order_math.dart';
import 'widgets/order_parts.dart';

class CartView extends GetView<CartController> {
  const CartView({super.key});

  @override
  Widget build(BuildContext context) => Obx(() {
    final items = controller.items.toList();
    if (items.isEmpty) return CartEmpty(controller);
    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: controller.load,
            child: SingleChildScrollView(
              key: const PageStorageKey('cart'),
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              child: PageContents(
                child: Column(
                  children: [
                    for (final item in items)
                      HomeCard(
                        key: ValueKey(item.id),
                        child: Column(
                          children: [
                            CartItemRow(item, page: 'cart'),
                            const SizedBox(height: 12),
                            _Note(item),
                          ],
                        ),
                      ),
                    _summary(),
                  ],
                ),
              ),
            ),
          ),
        ),
        OrderBottomBar(
          child: AuthButton(
            label: 'চেকআউটে যান',
            onTap: () => controller.root.open(DropshipperPaths.checkout),
          ),
        ),
      ],
    );
  });

  Widget _summary() {
    final subtotal = controller.subtotal;
    final profit = controller.profit;
    final margin = subtotal > 0 ? profit / subtotal * 100 : 0;
    return HomeCard(
      accent: AppColors.greenTextColor,
      child: Column(
        children: [
          OrderLine('মোট পণ্য', '${controller.pieces} টি'),
          OrderLine('কেনা দাম', taka(controller.cost)),
          OrderLine('বিক্রয়মূল্য', taka(subtotal)),
          const Divider(color: Color(0xFF1E293B)),
          OrderLine(
            'আপনার লাভ (${margin.toStringAsFixed(1)}%)',
            signedTaka(profit),
            isTotal: true,
            color: AppColors.greenTextColor,
          ),
        ],
      ),
    );
  }
}

/// The cart is loading, could not be opened, or has nothing in it.
class CartEmpty extends StatelessWidget {
  const CartEmpty(this.controller, {super.key});

  final CartController controller;

  @override
  Widget build(BuildContext context) => Obx(
    () => controller.loading.value
        ? const Padding(
            padding: EdgeInsets.all(12),
            child: HomeLoadingRows(count: 3, height: 130),
          )
        : controller.failed.value
        ? ProductMessage('কার্ট আনা যায়নি।', onRetry: controller.load)
        : ProductMessage(
            'আপনার কার্টে কোনো পণ্য নেই।',
            action: 'পণ্য দেখুন',
            onRetry: () => controller.root.open(DropshipperPaths.products),
          ),
  );
}

/// One item with its quantity and prices, in the cart and at checkout.
class CartItemRow extends GetView<CartController> {
  const CartItemRow(this.item, {super.key, required this.page});

  final CartItem item;

  /// `cart` or `checkout`, for the activity report.
  final String page;

  @override
  Widget build(BuildContext context) => OrderProduct(
    item.product,
    note: item.variant,
    below: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!item.product.orderable)
          HomeText(
            'এখন পাওয়া যাচ্ছে না, কার্ট থেকে সরিয়ে দিন',
            size: 12,
            color: AppColors.redTextColor,
          ),
        HomeText(
          'কেনা ${taka(item.cost)} · বিক্রয় ${taka(item.price)}'
          '${item.profit > 0 ? ' · লাভ ${taka(item.profit)}' : ''}',
          size: 12,
        ),
        Obx(() {
          final busy = controller.busy.value != 0;
          return Row(
            children: [
              QtyStepper(
                qty: item.qty,
                busy: busy,
                onChange: (by) => controller.changeQty(item, by, page: page),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  taka(item.lineTotal),
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    color: AppColors.homeTextColor1,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'কার্ট থেকে বাদ দিন',
                onPressed: busy
                    ? null
                    : () => controller.remove(item, page: page),
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.redTextColor,
                  size: 20,
                ),
              ),
            ],
          );
        }),
      ],
    ),
  );
}

class _Note extends StatefulWidget {
  const _Note(this.item);

  final CartItem item;

  @override
  State<_Note> createState() => _NoteState();
}

class _NoteState extends State<_Note> {
  late final _field = TextEditingController(text: widget.item.note);

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _field,
    maxLines: 2,
    minLines: 1,
    maxLength: 500,
    style: authInputStyle.copyWith(fontSize: 13),
    decoration: authDecoration(
      hint: 'কাস্টমার / ডেলিভারি নোট (ঐচ্ছিক)',
      suffix: IconButton(
        tooltip: 'নোট সেভ করুন',
        onPressed: () {
          FocusScope.of(context).unfocus();
          Get.find<CartController>().saveNote(widget.item, _field.text);
        },
        icon: Icon(Icons.check_rounded, color: AppColors.primaryColor),
      ),
    ),
  );
}
