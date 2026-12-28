import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../support_ticket_admin/view/support_ticket_admin_view.dart';
import '../controller/login_help_controller.dart';
import 'login_help_view.dart';

/// Support page with two tabs, like the web: Tickets and Login Help.
class SupportDeskAdminView extends GetView<LoginHelpController> {
  const SupportDeskAdminView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final help = controller.isOpen.value;
      return Column(
        children: [
          Container(
            color: AppColors.backgroundColor,
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
            child: Row(
              children: [
                _Tab(
                  label: 'Tickets',
                  selected: !help,
                  onTap: () => controller.openTab(false),
                ),
                _Tab(
                  label: 'Login Help',
                  count: controller.notMessaged.value,
                  selected: help,
                  onTap: () => controller.openTab(true),
                ),
              ],
            ),
          ),
          Expanded(
            child: help ? const LoginHelpView() : const SupportTicketAdminView(),
          ),
        ],
      );
    });
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.selected,
    required this.onTap,
    this.count = 0,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: selected
                      ? AppColors.primaryColor
                      : const Color(0xFF1E293B),
                  width: 2,
                ),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: selected
                        ? AppColors.homeTextColor1
                        : AppColors.homeTextColor3,
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
                if (count > 0) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.redTextColor.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$count',
                      style: TextStyle(
                        color: AppColors.redTextColor,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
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
}
