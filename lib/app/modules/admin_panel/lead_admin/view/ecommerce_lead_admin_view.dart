import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../controller/ecommerce_lead_admin_controller.dart';
import '../model/ecommerce_lead_admin_model.dart';
import '../model/lead_admin_model.dart';
import 'lead_admin_helpers.dart';
import 'lead_admin_sheets.dart';
import '../../wa_template_admin/view/wa_template_send_sheet.dart';

/// ইকমার্স ওয়েবসাইট লিড — mobile version of `/admin-panel/leads/ecommerce`.
class EcommerceLeadAdminView extends GetView<EcommerceLeadAdminController> {
  const EcommerceLeadAdminView({super.key});

  @override
  Widget build(BuildContext context) {
    controller.ensureLoaded();
    return ColoredBox(
      color: AppColors.backgroundColor,
      child: Obx(
        () => RefreshIndicator(
          onRefresh: controller.load,
          color: AppColors.primaryColor,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                  child: Text(
                    '/app/ecommerce-website পেজ থেকে সংগৃহীত লিডসমূহ',
                    style: TextStyle(
                      color: AppColors.homeTextColor3,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 46,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    children: [
                      for (final (value, label)
                          in EcommerceLeadOptions.statusTabs)
                        Padding(
                          padding: const EdgeInsets.only(right: 7),
                          child: ChoiceChip(
                            label: Text(label),
                            selected: controller.status.value == value,
                            onSelected: (_) => controller.setStatus(value),
                            selectedColor: AppColors.primaryColor.withValues(
                              alpha: .2,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              ..._body(context),
              SliverToBoxAdapter(child: _pagination()),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _body(BuildContext context) {
    Widget message(String text, {Color? color, Widget? action}) =>
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              children: [
                Text(
                  text,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: color ?? AppColors.homeTextColor3),
                ),
                if (action != null) action,
              ],
            ),
          ),
        );

    if (controller.isLoading.value && controller.leads.isEmpty) {
      return [message('লোড হচ্ছে…')];
    }
    if (controller.errorMessage.value != null && controller.leads.isEmpty) {
      return [
        message(
          controller.errorMessage.value!,
          color: AppColors.redTextColor,
          action: TextButton(
            onPressed: controller.load,
            child: const Text('Retry'),
          ),
        ),
      ];
    }
    if (controller.leads.isEmpty) {
      return [message('কোনো লিড পাওয়া যায়নি।')];
    }
    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        sliver: SliverList.builder(
          itemCount: controller.leads.length,
          itemBuilder: (context, i) => _EcommerceLeadCard(
            lead: controller.leads[i],
            controller: controller,
          ),
        ),
      ),
    ];
  }

  Widget _pagination() {
    final last = controller.lastPage.value;
    if (last <= 1) return const SizedBox.shrink();
    final page = controller.currentPage.value;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 6,
        runSpacing: 6,
        children: [
          for (var p = 1; p <= last; p++)
            SizedBox(
              width: 36,
              height: 36,
              child: p == page
                  ? FilledButton(
                      style: FilledButton.styleFrom(padding: EdgeInsets.zero),
                      onPressed: () {},
                      child: Text('$p'),
                    )
                  : OutlinedButton(
                      style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
                      onPressed: () => controller.changePage(p),
                      child: Text('$p'),
                    ),
            ),
        ],
      ),
    );
  }
}

class _EcommerceLeadCard extends StatelessWidget {
  const _EcommerceLeadCard({required this.lead, required this.controller});

  final EcommerceLeadAdminModel lead;
  final EcommerceLeadAdminController controller;

  @override
  Widget build(BuildContext context) {
    final type = EcommerceLeadOptions.types[lead.leadType];
    final status =
        LeadOptions.find(EcommerceLeadOptions.statuses, lead.status) ??
        EcommerceLeadOptions.statuses.first;
    final contact = lead.userPhone.isNotEmpty
        ? lead.userPhone
        : (lead.userEmail.isNotEmpty ? lead.userEmail : '—');
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lead.userName.isEmpty ? '—' : lead.userName,
                        style: TextStyle(
                          color: AppColors.homeTextColor1,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '$contact${lead.userId > 0 ? '  ·  #${lead.userId}' : ''}',
                        style: TextStyle(
                          color: AppColors.homeTextColor3,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                LeadPill.option(status),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: type?.$3 ?? const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    type?.$2 ?? Icons.public,
                    size: 14,
                    color: type?.$4 ?? const Color(0xFF6B7280),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    type?.$1 ?? lead.leadType,
                    style: TextStyle(
                      color: type?.$4 ?? const Color(0xFF6B7280),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              lead.message.isEmpty ? '—' : lead.message,
              style: TextStyle(color: AppColors.homeTextColor2, fontSize: 12.5),
            ),
            if (lead.adminNote.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'নোট: ${lead.adminNote}',
                  style: TextStyle(
                    color: AppColors.homeTextColor3,
                    fontSize: 11.5,
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    leadDateTime(lead.createdAt, withYear: true),
                    style: TextStyle(
                      color: AppColors.homeTextColor3,
                      fontSize: 11.5,
                    ),
                  ),
                ),
                if (lead.userPhone.isNotEmpty)
                  LeadContactButtons(
                    onCall: () => launchLeadUri(telUriFor(lead.userPhone)),
                    onWhatsApp: () => showWaTemplateSendSheet(
                      context,
                      targetType: 'ecommerce_lead',
                      targetId: lead.id,
                      phone: lead.userPhone,
                      name: lead.userName,
                      audiences: const ['ecommerce_lead'],
                      onSent: () =>
                          Get.find<EcommerceLeadAdminController>().load(),
                    ),
                  ),
              ],
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => _showUpdateSheet(context),
                child: const Text('আপডেট করুন'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showUpdateSheet(BuildContext context) {
    controller.prepareStatusUpdate(lead);
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF101725),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: Color(0xFF1E293B), width: 1),
      ),
      builder: (_) => _StatusUpdateSheet(lead: lead, controller: controller),
    );
  }
}

/// Web StatusUpdateModal: status + note, defaults to "contacted" for new leads.
class _StatusUpdateSheet extends StatelessWidget {
  const _StatusUpdateSheet({required this.lead, required this.controller});

  final EcommerceLeadAdminModel lead;
  final EcommerceLeadAdminController controller;

  Future<void> _save(BuildContext context) async {
    final error = await controller.updateStatus(
      lead,
      controller.updatingStatus.value,
      controller.noteController.text,
    );
    if (!context.mounted) return;
    if (error != null) {
      showLeadSnack(error, error: true);
      return;
    }
    Navigator.pop(context);
    showLeadSnack('লিড আপডেট করা হয়েছে');
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const LeadSheetTitle(title: 'লিড আপডেট করুন'),
              Obx(
                () => DropdownButtonFormField<String>(
                  initialValue: controller.updatingStatus.value,
                  dropdownColor: const Color(0xFF101725),
                  decoration: const InputDecoration(labelText: 'স্ট্যাটাস'),
                  items: [
                    for (final s in EcommerceLeadOptions.statuses)
                      DropdownMenuItem(value: s.value, child: Text(s.label)),
                  ],
                  onChanged: (v) {
                    if (v != null) controller.updatingStatus.value = v;
                  },
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller.noteController,
                minLines: 3,
                maxLines: 6,
                style: TextStyle(color: AppColors.homeTextColor1),
                decoration: const InputDecoration(
                  labelText: 'নোট',
                  hintText: 'যোগাযোগের বিস্তারিত লিখুন...',
                ),
              ),
              const SizedBox(height: 14),
              Obx(() {
                final saving = controller.isSaving.value;
                return FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(46),
                  ),
                  onPressed: saving ? null : () => _save(context),
                  child: Text(saving ? '…' : 'সংরক্ষণ করুন'),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
