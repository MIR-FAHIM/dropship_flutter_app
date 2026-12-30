import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../../common/site_links.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../common/bangla.dart';
import '../../common/choice_box.dart';
import '../../common/panel_sheet.dart';
import '../../experts_dropshipper/view/expert_details.dart' show FactLine;
import '../../home_dropshipper/view/home_card.dart';
import '../../products_dropshipper/model/product.dart' show taka;
import '../controller/store_orders_controller.dart';
import '../model/store_order.dart';

Future<void> showStoreOrder(BuildContext context, StoreOrder order) {
  Get.find<StoreOrdersController>().openDetails(order);
  return showPanelSheet<void>(context, const _DetailsSheet());
}

Future<void> editStoreOrder(BuildContext context, StoreOrder order) {
  Get.find<StoreOrdersController>().startEdit(order);
  return showPanelSheet<void>(context, _EditSheet(order));
}

class _DetailsSheet extends GetView<StoreOrdersController> {
  const _DetailsSheet();

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Obx(() {
      final order = controller.details.value!;
      final json = order.json;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const HomeCardTitle('Order Details'),
          if (controller.detailsProblem.isNotEmpty)
            AuthBanner(controller.detailsProblem.value),
          _box('Customer Info', [
            FactLine('Name', order.customer),
            FactLine(
              'Phone',
              order.phone,
              onTap: order.phone.isEmpty
                  ? null
                  : () => SiteLinks.open(
                      Uri(scheme: 'tel', path: order.phone.trim()),
                    ),
            ),
            FactLine('Address', order.address),
            FactLine('Division', order.place('division')),
            FactLine('District', order.place('district')),
            FactLine('Upazila', order.place('upazila')),
          ]),
          _box('Product Info', [
            FactLine('Product', order.product),
            FactLine('Product ID', '${json['product_id'] ?? '-'}'),
            FactLine('Product Page', order.pageTitle),
            FactLine('Variant', '${json['variant_id'] ?? '-'}'),
            FactLine('Quantity', '${order.quantity}'),
          ]),
          _box('Pricing Summary', [
            FactLine('Selling Price', taka(order.price)),
            FactLine('Delivery Charge', taka(order.delivery)),
            FactLine('Total', taka(order.total)),
            FactLine(
              'Outside Dhaka',
              json['is_outside_dhaka'] == true || json['is_outside_dhaka'] == 1
                  ? 'Yes'
                  : 'No',
            ),
          ]),
          _box('Order Status', [
            FactLine('Tracking', order.code),
            FactLine('Status', order.statusName),
            FactLine('Source', '${json['source'] ?? '-'}'),
            if (order.advert.isNotEmpty) FactLine('Ad', order.advert),
            if (order.sentToFacebook.isNotEmpty)
              FactLine('Facebook (server)', order.sentToFacebook),
            FactLine(
              'Main Order ID',
              order.orderId == null ? '-' : '#${order.orderId}',
              onTap: order.orderId == null
                  ? null
                  : () {
                      Navigator.pop(context);
                      controller.openMainOrder(order.orderId!);
                    },
            ),
            FactLine('Created', shortDateTime(json['created_at'])),
          ]),
        ],
      );
    }),
  );

  static Widget _box(String title, List<Widget> lines) => HomeCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [HomeCardTitle(title), ...lines],
    ),
  );
}

class _EditSheet extends GetView<StoreOrdersController> {
  const _EditSheet(this.order);

  final StoreOrder order;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Obx(() {
      final total = controller.newTotal.value;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const HomeCardTitle('Edit Landing Page Order'),
          HomeText(
            order.code.isEmpty ? 'Order #${order.id}' : order.code,
            size: 12.5,
          ),
          const SizedBox(height: 10),
          if (order.passed)
            const AuthBanner(
              'এই অর্ডারটি ResellerBrain-এ পাঠানো হয়েছে। এখানে বদলালে শুধু আপনার '
              'স্টোরের কপি বদলাবে, আসল অর্ডার বদলাবে না।',
              tone: AuthTone.warning,
            ),
          AuthField(
            label: 'Customer Name',
            controller: controller.nameField,
            maxLength: 255,
            textCapitalization: TextCapitalization.words,
          ),
          AuthField(
            label: 'Customer Phone',
            controller: controller.phoneField,
            maxLength: 50,
            keyboardType: TextInputType.phone,
          ),
          AuthField(
            label: 'Customer Address',
            controller: controller.addressField,
            maxLines: 3,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
          ),
          AuthField(
            label: 'Quantity',
            controller: controller.quantityField,
            keyboardType: TextInputType.number,
            onChanged: controller.count,
          ),
          AuthField(
            label: 'Selling Price',
            controller: controller.priceField,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: controller.count,
          ),
          AuthField(
            label: 'Delivery Charge',
            controller: controller.deliveryField,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: controller.count,
          ),
          ChoiceBox(
            label: 'Status',
            value: controller.newStatus.value,
            choices: {
              // "Passed" is set by passing it: chosen by hand, no real order
              // would be made and the button to pass it would be gone.
              for (final MapEntry(:key, :value) in StoreOrder.statuses.entries)
                if (key != StoreOrder.passedStatus || order.passed) key: value,
              if (!StoreOrder.statuses.containsKey(order.status))
                order.status: order.status,
            },
            onChanged: controller.newStatus.call,
          ),
          HomeCard(
            child: Row(
              children: [
                const Expanded(child: HomeText('Total Amount')),
                Text(
                  total == null ? '—' : taka(total),
                  style: TextStyle(
                    color: AppColors.homeTextColor1,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          AuthButton(
            label: 'Save Order',
            icon: Icons.save_rounded,
            loading: controller.saving.value,
            loadingLabel: 'Saving…',
            onTap: () async {
              final saved = await controller.saveEdit(order);
              if (saved && context.mounted) Navigator.pop(context);
            },
          ),
        ],
      );
    }),
  );
}
