import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../lead_admin/view/lead_admin_helpers.dart' show showLeadSnack;
import '../controller/wa_template_admin_controller.dart';
import '../model/wa_template_model.dart';

const _cardBg = Color(0xFF101725);
const _fieldBg = Color(0xFF090D13);
const _border = Color(0xFF1E293B);
const _waGreen = Color(0xFF25D366);

/// Drawer → WhatsApp Templates (web: `/admin-panel/whatsapp/templates`).
/// The same templates are used by "WhatsApp" on leads, ecommerce leads, etc.
class WaTemplateAdminView extends GetView<WaTemplateAdminController> {
  const WaTemplateAdminView({super.key});

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.homeTextColor3;
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF128C4A),
        foregroundColor: Colors.white,
        onPressed: () => _openEditor(context, null),
        icon: const Icon(Icons.add),
        label: const Text('New template'),
      ),
      body: RefreshIndicator(
        onRefresh: controller.refreshAll,
        child: Obx(() {
          final items = controller.visibleTemplates;
          final audiences = controller.variables.value.allAudiences.isNotEmpty
              ? controller.variables.value.allAudiences
              : waAudienceLabels.keys.toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 96),
            children: [
              Text(
                'লিড, ড্রপশিপার ও অন্যদের WhatsApp মেসেজের টেমপ্লেট। '
                '{name}-এর মতো জায়গাগুলো পাঠানোর সময় ওই মানুষের তথ্য দিয়ে নিজে থেকে ভরে যায়। '
                'ওয়েবের অ্যাডমিন প্যানেলের সাথে একই টেমপ্লেট।',
                style: TextStyle(color: muted, fontSize: 12.5, height: 1.4),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller.searchController,
                style: TextStyle(color: AppColors.homeTextColor1, fontSize: 14),
                decoration: _deco('নাম বা মেসেজ দিয়ে খুঁজুন').copyWith(
                  prefixIcon: Icon(Icons.search, color: muted, size: 20),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _FilterChip(
                      label: 'সব',
                      selected: controller.audienceFilter.value.isEmpty,
                      onTap: () => controller.setAudienceFilter(''),
                    ),
                    for (final a in audiences)
                      _FilterChip(
                        label: waAudienceLabel(a),
                        selected: controller.audienceFilter.value == a,
                        onTap: () => controller.setAudienceFilter(a),
                      ),
                  ],
                ),
              ),
              Row(
                children: [
                  Text(
                    '${items.length} টেমপ্লেট',
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                  const Spacer(),
                  Text('বন্ধগুলোও দেখান', style: TextStyle(color: muted, fontSize: 12)),
                  Switch(
                    value: controller.showInactive.value,
                    activeThumbColor: _waGreen,
                    onChanged: (v) => controller.showInactive.value = v,
                  ),
                ],
              ),
              if (controller.isLoading.value && controller.templates.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator(color: _waGreen)),
                )
              else if (controller.errorMessage.value != null)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Text(
                        controller.errorMessage.value!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.homeTextColor2),
                      ),
                      TextButton(
                        onPressed: controller.loadTemplates,
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                )
              else if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    'কোনো টেমপ্লেট নেই। নিচের "New template" দিয়ে যোগ করুন।',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: muted),
                  ),
                )
              else
                for (final t in items)
                  _TemplateTile(
                    template: t,
                    busy: controller.busyId.value == t.id,
                    onEdit: () => _openEditor(context, t),
                    onToggle: () async {
                      final error = await controller.toggleActive(t);
                      if (error != null) showLeadSnack(error, error: true);
                    },
                    onDelete: () => _confirmDelete(context, t),
                  ),
            ],
          );
        }),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WaTemplateModel t) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _cardBg,
        title: Text('Delete "${t.name}"?', style: TextStyle(color: AppColors.homeTextColor1)),
        content: Text(
          'আগে পাঠানো মেসেজের ইতিহাসে এর নাম থেকে যাবে।',
          style: TextStyle(color: AppColors.homeTextColor2),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Delete', style: TextStyle(color: AppColors.redTextColor)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final error = await controller.delete(t);
    showLeadSnack(error ?? 'Template deleted', error: error != null);
  }

  Future<void> _openEditor(BuildContext context, WaTemplateModel? t) {
    controller.startEdit(t);
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: _border),
      ),
      builder: (_) => _TemplateEditorSheet(controller: controller),
    );
  }
}

InputDecoration _deco(String hint, {String? label}) {
  final muted = AppColors.homeTextColor3;
  return InputDecoration(
    hintText: hint,
    labelText: label,
    labelStyle: TextStyle(color: muted),
    hintStyle: TextStyle(color: muted.withValues(alpha: 0.7), fontSize: 13),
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
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        labelStyle: TextStyle(
          color: selected ? Colors.white : AppColors.homeTextColor2,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        selectedColor: const Color(0xFF128C4A),
        backgroundColor: _fieldBg,
        side: BorderSide(color: selected ? _waGreen : _border),
        showCheckmark: false,
      ),
    );
  }
}

class _TemplateTile extends StatelessWidget {
  const _TemplateTile({
    required this.template,
    required this.busy,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
  });

  final WaTemplateModel template;
  final bool busy;
  final VoidCallback onEdit;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.homeTextColor3;
    final t = template;
    return Opacity(
      opacity: t.isActive ? 1 : 0.55,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.description_outlined, color: _waGreen, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    t.name,
                    style: TextStyle(
                      color: AppColors.homeTextColor1,
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                    ),
                  ),
                ),
                if (busy)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: _waGreen),
                  )
                else
                  Switch(
                    value: t.isActive,
                    activeThumbColor: _waGreen,
                    onChanged: (_) => onToggle(),
                  ),
              ],
            ),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                _Pill(waAudienceLabel(t.audience), AppColors.accentViolet),
                _Pill(waLanguageLabels[t.language] ?? t.language, AppColors.accentBlue),
                _Pill('${t.usageCount} বার ব্যবহার', muted),
                if (!t.isActive) _Pill('বন্ধ', AppColors.redTextColor),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              t.body,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AppColors.homeTextColor2, fontSize: 12.5, height: 1.4),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit'),
                ),
                TextButton.icon(
                  onPressed: busy ? null : onDelete,
                  icon: Icon(Icons.delete_outline, size: 18, color: AppColors.redTextColor),
                  label: Text('Delete', style: TextStyle(color: AppColors.redTextColor)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.text, this.color);

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}

class _TemplateEditorSheet extends StatelessWidget {
  const _TemplateEditorSheet({required this.controller});

  final WaTemplateAdminController controller;

  @override
  Widget build(BuildContext context) {
    final textColor = AppColors.homeTextColor1;
    final muted = AppColors.homeTextColor3;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.92),
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 14, 16, MediaQuery.of(context).viewInsets.bottom + 16),
          child: SingleChildScrollView(
            child: Obx(() {
              final vars = controller.variables.value;
              final audiences = vars.allAudiences.isNotEmpty ? vars.allAudiences : waAudienceLabels.keys.toList();
              final audience = audiences.contains(controller.formAudience.value)
                  ? controller.formAudience.value
                  : audiences.first;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          controller.editing.value == null ? 'New template' : 'Edit template',
                          style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.w700),
                        ),
                      ),
                      IconButton(onPressed: Get.back, icon: Icon(Icons.close, color: muted)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: controller.formNameController,
                    style: TextStyle(color: textColor),
                    decoration: _deco('যেমন: Inactive dropshipper — Take Care', label: 'নাম *'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: DropdownButtonFormField<String>(
                          initialValue: audience,
                          isExpanded: true,
                          dropdownColor: _cardBg,
                          style: TextStyle(color: textColor, fontSize: 14),
                          decoration: _deco('', label: 'কার জন্য *'),
                          items: [
                            for (final a in audiences)
                              DropdownMenuItem(value: a, child: Text(waAudienceLabel(a))),
                          ],
                          onChanged: (v) {
                            if (v != null) controller.formAudience.value = v;
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: DropdownButtonFormField<String>(
                          initialValue: controller.formLanguage.value,
                          dropdownColor: _cardBg,
                          style: TextStyle(color: textColor, fontSize: 14),
                          decoration: _deco('', label: 'ভাষা'),
                          items: [
                            for (final e in waLanguageLabels.entries)
                              DropdownMenuItem(value: e.key, child: Text(e.value)),
                          ],
                          onChanged: (v) {
                            if (v != null) controller.formLanguage.value = v;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: controller.formBodyController,
                    minLines: 6,
                    maxLines: 14,
                    maxLength: 4096,
                    style: TextStyle(color: textColor, fontSize: 13.5, height: 1.45),
                    decoration: _deco('মেসেজ লিখুন… {name} ভাই, কেমন আছেন?', label: 'মেসেজ *')
                        .copyWith(counterStyle: TextStyle(color: muted)),
                  ),
                  if (vars.variables.isNotEmpty) ...[
                    Text(
                      'ট্যাপ করে বসান (পাঠানোর সময় ওই মানুষের তথ্য দিয়ে ভরে যাবে):',
                      style: TextStyle(color: muted, fontSize: 11.5),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final v in vars.variables)
                          Tooltip(
                            message: '${v.label} — যেমন: ${v.example}',
                            child: ActionChip(
                              label: Text('{${v.key}}'),
                              labelStyle: const TextStyle(color: _waGreen, fontSize: 11.5),
                              backgroundColor: _fieldBg,
                              side: const BorderSide(color: _border),
                              onPressed: () => controller.insertVariable(v.key),
                            ),
                          ),
                      ],
                    ),
                  ],
                  if (controller.formPreview.value.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text('প্রিভিউ (উদাহরণের তথ্য দিয়ে):', style: TextStyle(color: muted, fontSize: 11.5)),
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0B2A1C),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _waGreen.withValues(alpha: 0.35)),
                      ),
                      child: SelectableText(
                        controller.formPreview.value,
                        style: TextStyle(color: textColor, fontSize: 13, height: 1.45),
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: controller.formActive.value,
                    activeThumbColor: _waGreen,
                    onChanged: (v) => controller.formActive.value = v,
                    title: Text('চালু (মেসেজ পাঠানোর সময় দেখাবে)', style: TextStyle(color: textColor, fontSize: 13.5)),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: controller.isSaving.value
                          ? null
                          : () async {
                              final error = await controller.save();
                              if (error != null) {
                                showLeadSnack(error, error: true);
                                return;
                              }
                              Get.back<void>();
                              showLeadSnack('Template saved');
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF128C4A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: controller.isSaving.value
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('Save template'),
                    ),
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
