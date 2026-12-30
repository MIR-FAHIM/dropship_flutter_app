import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../checkout_dropshipper/view/widgets/order_parts.dart'
    show OrderLine;
import '../../common/bangla.dart';
import '../../common/page_contents.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../products_dropshipper/model/product.dart' show taka;
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/order_tracking_controller.dart';
import '../model/courier_tracking.dart';
import 'widgets/order_bits.dart';

class OrderTrackingView extends GetView<OrderTrackingController> {
  const OrderTrackingView({super.key});

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    key: const PageStorageKey('track-order'),
    padding: const EdgeInsets.all(12),
    child: PageContents(
      child: Column(
        children: [
          HomeCard(
            child: Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const HomeCardTitle('Track Your Order'),
                  TextField(
                    controller: controller.field,
                    onSubmitted: (_) => controller.submit(),
                    textInputAction: TextInputAction.search,
                    textCapitalization: TextCapitalization.characters,
                    autocorrect: false,
                    style: authInputStyle,
                    decoration: authDecoration(
                      hint: 'Enter Consignment ID',
                      icon: Icons.search_rounded,
                      error: controller.inputProblem.isEmpty
                          ? null
                          : controller.inputProblem.value,
                    ),
                  ),
                  const SizedBox(height: 12),
                  AuthButton(
                    label: 'Track Now',
                    loading: controller.loading.value,
                    loadingLabel: 'Tracking…',
                    onTap: controller.submit,
                  ),
                ],
              ),
            ),
          ),
          Obx(() {
            final parcel = controller.parcel.value;
            if (parcel != null) return _parcel(parcel);
            if (controller.loading.value) {
              return const HomeLoadingRows(height: 120);
            }
            return controller.problem.isNotEmpty
                ? ProductMessage(
                    controller.problem.value,
                    onRetry: controller.load,
                  )
                : ProductMessage(
                    'Your delivery details and shipment journey will appear '
                    'here.',
                    action: 'My Orders',
                    onRetry: () =>
                        controller.root.open(DropshipperPaths.orders),
                  );
          }),
        ],
      ),
    ),
  );

  Widget _parcel(ParcelTracking parcel) {
    final color = switch (parcel.tone) {
      StepTone.good => AppColors.greenTextColor,
      StepTone.problem => AppColors.redTextColor,
      StepTone.normal => AppColors.accentBlue,
    };
    final expected = shortDateTime(parcel.expectedAt).split(',').first;
    final amount = parcel.amount;
    return Column(
      children: [
        HomeCard(
          accent: color,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeText('Current Status', size: 12),
              Text(
                parcel.status.isEmpty ? 'Status not available' : parcel.status,
                style: TextStyle(
                  color: color,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: HomeText(
                      '#${parcel.consignment}',
                      color: AppColors.homeTextColor1,
                    ),
                  ),
                  CopyButton(
                    parcel.consignment,
                    tooltip: 'Copy Consignment ID',
                  ),
                ],
              ),
              OrderLine(
                'Est. Delivery',
                expected.isEmpty ? 'Not available' : expected,
              ),
              if (amount != null) OrderLine('Price', taka(amount)),
              if (parcel.orderNumber.isNotEmpty)
                OrderLine('Order Number', parcel.orderNumber),
            ],
          ),
        ),
        HomeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const HomeCardTitle('Receiver Details'),
              HomeText(
                parcel.receiver.isEmpty ? 'Not available' : parcel.receiver,
                color: AppColors.homeTextColor1,
              ),
              if (parcel.destination.isNotEmpty) HomeText(parcel.destination),
              if (parcel.sender.isNotEmpty) ...[
                const SizedBox(height: 12),
                const HomeCardTitle('Sender Details'),
                HomeText(parcel.sender, color: AppColors.homeTextColor1),
                if (parcel.senderPhone.isNotEmpty)
                  PhoneText(parcel.senderPhone),
              ],
            ],
          ),
        ),
        HomeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const HomeCardTitle('Shipment Journey'),
              parcel.steps.isEmpty
                  ? const HomeText('Shipment history is not available yet.')
                  : StepTimeline(parcel.steps, first: 20),
              HomeText(
                'Delivery updates are provided by CarryBee.',
                size: 11.5,
                color: AppColors.homeTextColor3,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
