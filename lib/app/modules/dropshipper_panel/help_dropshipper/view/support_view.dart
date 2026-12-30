import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../common/bangla.dart';
import '../../common/money_boxes.dart';
import '../../common/page_contents.dart';
import '../../common/panel_page.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../orders_dropshipper/view/widgets/order_bits.dart' show OrderTag;
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/support_controller.dart';
import '../model/support_ticket.dart';
import 'ticket_sheet.dart';

Color ticketStatusColor(String status) => switch (status) {
  'open' => AppColors.golden,
  'in progress' => AppColors.accentBlue,
  'resolved' => AppColors.greenTextColor,
  _ => AppColors.homeTextColor3,
};

class SupportView extends GetView<SupportController> {
  const SupportView({super.key});

  @override
  Widget build(BuildContext context) => PanelPage(
    name: 'support',
    onRefresh: controller.load,
    slivers: [
      SliverToBoxAdapter(
        child: PageContents(
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MoneyBoxes(format: groupDigits, [
                    ('Total', controller.count(), AppColors.homeTextColor1),
                    ('Open', controller.count('open'), AppColors.golden),
                    (
                      'Resolved',
                      controller.count('resolved'),
                      AppColors.greenTextColor,
                    ),
                  ]),
                  const SizedBox(height: 14),
                  const _Form(),
                  const HomeCardTitle('Submitted Tickets'),
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final MapEntry(:key, :value)
                          in SupportTicket.statuses.entries)
                        ProductChip(
                          value,
                          selected: controller.status.value == key,
                          onTap: () => controller.status.value = key,
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
      ),
      Obx(_tickets),
    ],
  );

  Widget _tickets() {
    final all = controller.tickets.value;
    final rows = controller.visible;
    if (all == null) {
      return SliverToBoxAdapter(
        child: controller.loading.value
            ? const HomeLoadingRows(height: 90)
            : ProductMessage(
                controller.loadProblem.value,
                onRetry: controller.load,
              ),
      );
    }
    if (rows.isEmpty) {
      return SliverToBoxAdapter(
        child: ProductMessage(
          all.isEmpty
              ? 'No tickets submitted yet.'
              : 'No tickets found for this filter.',
        ),
      );
    }
    return SliverList.builder(
      itemCount: rows.length,
      itemBuilder: (_, index) => _TicketCard(rows[index]),
    );
  }
}

class _TicketCard extends StatelessWidget {
  const _TicketCard(this.ticket);

  final SupportTicket ticket;

  @override
  Widget build(BuildContext context) => HomeCard(
    padding: EdgeInsets.zero,
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => showTicketSheet(context, ticket),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Expanded(
                    child: Text(
                      ticket.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.homeTextColor1,
                        fontSize: 13.5,
                        height: 1.4,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  OrderTag(
                    ticket.statusLabel,
                    color: ticketStatusColor(ticket.status),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              HomeText(
                [
                  '#${ticket.id}',
                  ticket.typeLabel,
                  if (ticket.orderId != null) 'Order #${ticket.orderId}',
                ].join(' · '),
                size: 12,
                color: AppColors.homeTextColor3,
              ),
              HomeText(
                shortDateTime(ticket.createdAt),
                size: 12,
                color: AppColors.homeTextColor3,
              ),
              if (ticket.adminNote.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  'Admin Note: ${ticket.adminNote}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.greenTextColor,
                    fontSize: 12.5,
                    height: 1.45,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

class _Form extends GetView<SupportController> {
  const _Form();

  @override
  Widget build(BuildContext context) => HomeCard(
    child: Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const HomeCardTitle('Submit New Ticket'),
          const AuthLabel('Support Type'),
          Wrap(
            spacing: 6,
            children: [
              for (final MapEntry(:key, :value) in SupportTicket.types.entries)
                ProductChip(
                  value,
                  selected: controller.type.value == key,
                  onTap: () => controller.type.value = key,
                ),
            ],
          ),
          const SizedBox(height: 12),
          const AuthLabel('Order', note: 'Optional'),
          _orders(),
          const SizedBox(height: 16),
          AuthField(
            label: 'Title',
            isRequired: true,
            controller: controller.titleField,
            hint: 'Brief description of your issue',
            maxLength: 255,
            textCapitalization: TextCapitalization.sentences,
          ),
          AuthField(
            label: 'Detailed Description',
            isRequired: true,
            controller: controller.textField,
            hint: 'Describe your issue or request in detail...',
            maxLines: 5,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            textCapitalization: TextCapitalization.sentences,
          ),
          if (controller.problem.isNotEmpty)
            AuthBanner(controller.problem.value),
          AuthButton(
            label: 'Submit Ticket',
            loading: controller.sending.value,
            loadingLabel: 'Submitting...',
            onTap: controller.submit,
          ),
        ],
      ),
    ),
  );

  Widget _orders() => InputDecorator(
    decoration: authDecoration(icon: Icons.receipt_long_outlined),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<int?>(
        value: controller.orderId.value,
        isExpanded: true,
        isDense: true,
        menuMaxHeight: 420,
        dropdownColor: const Color(0xFF101725),
        style: authInputStyle,
        items: [
          const DropdownMenuItem(value: null, child: Text('Select an order')),
          for (final order in controller.orders)
            DropdownMenuItem(
              value: order.id,
              child: Text(
                [
                  order.number,
                  if (order.customer.isNotEmpty) order.customer,
                  order.status.isEmpty ? 'Pending' : order.status,
                ].join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        onChanged: (id) => controller.orderId.value = id,
      ),
    ),
  );
}
