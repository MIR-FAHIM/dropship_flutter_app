import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/bangla.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../orders_dropshipper/view/widgets/order_bits.dart' show OrderTag;
import '../controller/support_controller.dart';
import '../model/support_ticket.dart';
import 'support_view.dart' show ticketStatusColor;

Future<void> showTicketSheet(BuildContext context, SupportTicket ticket) {
  Get.find<SupportController>().startEdit(ticket);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: const Color(0xFF0E1521),
    builder: (_) => _TicketSheet(ticket),
  );
}

/// One ticket. Its text can be changed until it is resolved or closed.
class _TicketSheet extends GetView<SupportController> {
  const _TicketSheet(this.ticket);

  final SupportTicket ticket;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HomeCardTitle(
              ticket.title,
              trailing: OrderTag(
                ticket.statusLabel,
                color: ticketStatusColor(ticket.status),
              ),
            ),
            HomeText(
              [
                'Ticket #${ticket.id}',
                ticket.typeLabel,
                shortDateTime(ticket.createdAt),
              ].where((text) => text.isNotEmpty).join(' · '),
              size: 12,
              color: AppColors.homeTextColor3,
            ),
            if (ticket.orderId case final order?)
              Align(
                alignment: Alignment.centerLeft,
                child: HomeSmallButton(
                  'Order #$order →',
                  onTap: () {
                    Navigator.pop(context);
                    controller.root.open(DropshipperPaths.order(order));
                  },
                ),
              ),
            const SizedBox(height: 14),
            if (ticket.adminNote.isNotEmpty)
              AuthBanner(
                ticket.adminNote,
                title: 'Admin Note:',
                tone: AuthTone.success,
              ),
            if (ticket.isActive)
              ..._edit(context)
            else
              HomeText(ticket.description, size: 13.5),
          ],
        ),
      ),
    ),
  );

  List<Widget> _edit(BuildContext context) => [
    AuthField(
      label: 'Edit Description',
      controller: controller.editField,
      maxLines: 5,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      textCapitalization: TextCapitalization.sentences,
    ),
    Obx(
      () => Column(
        children: [
          if (controller.editProblem.isNotEmpty)
            AuthBanner(controller.editProblem.value),
          AuthButton(
            label: 'Save Changes',
            loading: controller.saving.value,
            loadingLabel: 'Saving...',
            icon: Icons.check_rounded,
            onTap: () async {
              final saved = await controller.saveEdit(ticket);
              if (saved && context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
    ),
  ];
}
