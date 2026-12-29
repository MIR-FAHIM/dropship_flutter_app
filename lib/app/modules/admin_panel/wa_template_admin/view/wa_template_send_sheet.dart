import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../lead_admin/view/lead_admin_helpers.dart' show showLeadSnack;
import '../controller/wa_template_send_controller.dart';
import '../model/wa_ready_message.dart';
import '../model/wa_template_model.dart';

const _sheetBg = Color(0xFF101725);
const _fieldBg = Color(0xFF090D13);
const _border = Color(0xFF1E293B);
const _waGreen = Color(0xFF25D366);

/// "WhatsApp message" sheet with the shared templates (same as the web's
/// WaTemplateSendModal):
///
///   showWaTemplateSendSheet(context, targetType: 'lead', targetId: lead.id,
///       phone: lead.phone, name: lead.name, audiences: ['lead', lead.role],
///       onSent: () => controller.refreshLead(lead.id));
///
/// targetType: lead | ecommerce_lead | user | wa_conversation | phone.
/// [readyMessages]: offered in place of the saved templates; [startWith] is the
/// one that is open first.
/// Sending records the message on the server, which also logs the lead
/// contact (or marks an ecommerce lead contacted); [onSent] runs after that.
Future<void> showWaTemplateSendSheet(
  BuildContext context, {
  required String targetType,
  int? targetId,
  String? phone,
  String? name,
  List<String> audiences = const [],
  List<WaReadyMessage> readyMessages = const [],
  int startWith = 0,
  Future<void> Function()? onSent,
}) {
  final tag = 'wa-send-${DateTime.now().microsecondsSinceEpoch}';
  final controller = Get.put(
    WaTemplateSendController(
      targetType: targetType,
      targetId: targetId,
      phone: phone,
      name: name,
      audiences: audiences,
      readyMessages: readyMessages,
      startWith: startWith,
    ),
    tag: tag,
  );

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: _sheetBg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      side: BorderSide(color: _border, width: 1),
    ),
    builder: (_) =>
        _WaTemplateSendSheet(controller: controller, onSent: onSent),
  ).whenComplete(() => Get.delete<WaTemplateSendController>(tag: tag));
}

String _fmt(DateTime? d) {
  if (d == null) return '';
  final l = d.toLocal();
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final h = l.hour % 12 == 0 ? 12 : l.hour % 12;
  final m = l.minute.toString().padLeft(2, '0');
  return '${l.day} ${months[l.month - 1]}, $h:$m ${l.hour < 12 ? 'AM' : 'PM'}';
}

class _WaTemplateSendSheet extends StatelessWidget {
  const _WaTemplateSendSheet({required this.controller, this.onSent});

  final WaTemplateSendController controller;
  final Future<void> Function()? onSent;

  @override
  Widget build(BuildContext context) {
    final textColor = AppColors.homeTextColor1;
    final muted = AppColors.homeTextColor3;
    final maxHeight = MediaQuery.of(context).size.height * 0.9;

    InputDecoration deco(String hint, {Widget? prefix}) => InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: muted.withValues(alpha: 0.7), fontSize: 13),
      prefixIcon: prefix,
      isDense: true,
      filled: true,
      fillColor: _fieldBg,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _waGreen),
      ),
    );

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            14,
            16,
            MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: SingleChildScrollView(
            child: Obx(() {
              final phone = controller.toPhone;
              final name = controller.toName;
              final templates = controller.visibleTemplates;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      const Icon(Icons.chat_rounded, color: _waGreen),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'WhatsApp মেসেজ',
                              style: TextStyle(
                                color: textColor,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${(name ?? '').isEmpty ? '—' : name}'
                              '${(phone ?? '').isEmpty ? ' · ফোন নম্বর নেই' : ' · $phone'}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: muted, fontSize: 12.5),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: Get.back,
                        icon: Icon(Icons.close, color: muted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (controller.readyMessages.isNotEmpty)
                    Row(
                      children: [
                        for (final (i, m) in controller.readyMessages.indexed)
                          Expanded(
                            child: _TemplateCard(
                              title: m.title,
                              subtitle: m.subtitle,
                              body: '',
                              selected: controller.readyIndex.value == i,
                              onTap: () => controller.pickReady(i),
                            ),
                          ),
                      ],
                    )
                  else ...[
                    // Template list
                    TextField(
                      controller: controller.searchController,
                      style: TextStyle(color: textColor, fontSize: 13.5),
                      decoration: deco(
                        'টেমপ্লেট খুঁজুন',
                        prefix: Icon(Icons.search, color: muted, size: 18),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 132,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _TemplateCard(
                            title: '✏️ নিজে লিখুন',
                            subtitle: 'টেমপ্লেট ছাড়া',
                            body: '',
                            selected: controller.selectedId.value == null,
                            onTap: () => controller.pick(null),
                          ),
                          if (controller.isLoadingTemplates.value)
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Center(
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: muted,
                                  ),
                                ),
                              ),
                            ),
                          if (!controller.isLoadingTemplates.value &&
                              templates.isEmpty)
                            Container(
                              width: 200,
                              padding: const EdgeInsets.all(12),
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'এই ধরনের কোনো টেমপ্লেট নেই। Drawer → WhatsApp Templates থেকে যোগ করুন।',
                                style: TextStyle(color: muted, fontSize: 12),
                              ),
                            ),
                          for (final t in templates)
                            _TemplateCard(
                              title: t.name,
                              subtitle: waAudienceLabel(t.audience),
                              body: t.body,
                              selected: controller.selectedId.value == t.id,
                              onTap: () async {
                                final error = await controller.pick(t);
                                if (error != null) {
                                  showLeadSnack(error, error: true);
                                }
                              },
                            ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),

                  // Message
                  Stack(
                    children: [
                      TextField(
                        controller: controller.textController,
                        minLines: 7,
                        maxLines: 14,
                        maxLength: 4096,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 13.5,
                          height: 1.45,
                        ),
                        decoration: deco(
                          'মেসেজ লিখুন অথবা উপরে থেকে একটি টেমপ্লেট বাছুন',
                        ).copyWith(counterStyle: TextStyle(color: muted)),
                      ),
                      if (controller.isRendering.value)
                        const Positioned(
                          right: 12,
                          top: 12,
                          child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: _waGreen,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (controller.missing.isNotEmpty)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(top: 4),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.golden.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'এই তথ্যগুলো পাওয়া যায়নি, তাই ফাঁকা রাখা হয়েছে: '
                        '${controller.missing.map((k) => '{$k}').join(', ')} — পাঠানোর আগে দেখে নিন।',
                        style: TextStyle(
                          color: AppColors.golden,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  if (controller.recent.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'আগে পাঠানো: ${controller.recent.map((s) => '${s.templateName ?? 'নিজে লেখা'} (${_fmt(s.createdAt)}${(s.senderName ?? '').isNotEmpty ? ', ${s.senderName}' : ''})').join(' · ')}',
                        style: TextStyle(color: muted, fontSize: 11.5),
                      ),
                    ),
                  const SizedBox(height: 14),

                  // Actions
                  Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: controller.hasText.value
                            ? () async {
                                final error = await controller.copy();
                                showLeadSnack(
                                  error ?? 'মেসেজ কপি হয়েছে',
                                  error: error != null,
                                );
                              }
                            : null,
                        icon: const Icon(Icons.copy_rounded, size: 18),
                        label: const Text('কপি'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: textColor,
                          side: const BorderSide(color: _border),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: (phone ?? '').isEmpty
                              ? null
                              : () async {
                                  final error = await controller.openWhatsApp();
                                  if (error != null) {
                                    showLeadSnack(error, error: true);
                                    return;
                                  }
                                  Get.back<void>();
                                  if (onSent != null) await onSent!();
                                },
                          icon: const Icon(Icons.open_in_new_rounded),
                          label: const Text('WhatsApp-এ খুলুন'),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF128C4A),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({
    required this.title,
    required this.subtitle,
    required this.body,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String body;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.homeTextColor3;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          width: 190,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: selected ? _waGreen.withValues(alpha: 0.10) : _fieldBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? _waGreen : _border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.homeTextColor1,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 2),
              Text(subtitle, style: TextStyle(color: muted, fontSize: 11)),
              if (body.isNotEmpty) ...[
                const SizedBox(height: 6),
                Expanded(
                  child: Text(
                    body,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: muted, fontSize: 11, height: 1.35),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
