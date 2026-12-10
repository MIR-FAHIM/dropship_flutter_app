import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../controller/lead_admin_controller.dart';
import '../model/lead_admin_model.dart';
import 'lead_admin_helpers.dart';

// ---------------------------------------------------------------------------
// New lead / Edit lead (web: QuickAddLead + LeadEditModal)
// ---------------------------------------------------------------------------

Future<void> showLeadWhatsAppTemplateSheet(
  BuildContext context,
  LeadAdminController controller, {
  required String recipientName,
  required String phone,
  String initialTemplateId = 'inactive',
  Future<void> Function()? onOpened,
}) {
  controller.whatsAppTemplateId.value = initialTemplateId;
  controller.whatsAppProductLinkController.clear();
  controller.whatsAppProductLink.value = '';

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF101725),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      side: BorderSide(color: Color(0xFF1E293B), width: 1),
    ),
    builder: (_) => _LeadWhatsAppTemplateSheet(
      controller: controller,
      recipientName: recipientName,
      phone: phone,
      onOpened: onOpened,
    ),
  );
}

class _LeadWhatsAppTemplateSheet extends StatelessWidget {
  const _LeadWhatsAppTemplateSheet({
    required this.controller,
    required this.recipientName,
    required this.phone,
    this.onOpened,
  });

  final LeadAdminController controller;
  final String recipientName;
  final String phone;
  final Future<void> Function()? onOpened;

  @override
  Widget build(BuildContext context) {
    final textColor = AppColors.homeTextColor1;
    final mutedColor = AppColors.homeTextColor3;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          18,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Obx(() {
            final selected = controller.whatsAppTemplateId.value;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.chat_rounded, color: Color(0xFF25D366)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'WhatsApp message',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: Get.back,
                      icon: Icon(Icons.close, color: mutedColor),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'For ${recipientName.trim().isEmpty ? phone : recipientName}',
                  style: TextStyle(color: mutedColor, fontSize: 13),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: selected,
                  dropdownColor: const Color(0xFF101725),
                  style: TextStyle(color: textColor, fontSize: 14),
                  decoration: InputDecoration(
                    labelText: 'Choose a template',
                    labelStyle: TextStyle(color: mutedColor),
                    filled: true,
                    fillColor: const Color(0xFF090D13),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF1E293B)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF1E293B)),
                    ),
                  ),
                  items: LeadAdminController.whatsAppTemplates.entries
                      .map(
                        (entry) => DropdownMenuItem<String>(
                          value: entry.key,
                          child: Text(entry.value),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      controller.whatsAppTemplateId.value = value;
                    }
                  },
                ),
                if (selected == 'product') ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: controller.whatsAppProductLinkController,
                    onChanged: (value) =>
                        controller.whatsAppProductLink.value = value,
                    style: TextStyle(color: textColor),
                    keyboardType: TextInputType.url,
                    decoration: InputDecoration(
                      labelText: 'Product link',
                      hintText: 'https://…',
                      labelStyle: TextStyle(color: mutedColor),
                      hintStyle: TextStyle(
                        color: mutedColor.withValues(alpha: 0.6),
                      ),
                      filled: true,
                      fillColor: const Color(0xFF090D13),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF1E293B)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF1E293B)),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF090D13),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF1E293B)),
                  ),
                  child: SelectableText(
                    controller.whatsAppMessagePreview(recipientName),
                    style: TextStyle(
                      color: textColor,
                      fontSize: 13.5,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => controller.sendWhatsAppTemplate(
                      phone,
                      recipientName,
                      onOpened: onOpened,
                    ),
                    icon: const Icon(Icons.open_in_new_rounded),
                    label: const Text('Open WhatsApp'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF128C4A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

Future<void> showLeadFormSheet(
  BuildContext context,
  LeadAdminController controller, {
  LeadAdminModel? lead,
}) {
  if (lead != null) {
    controller.prepareEditLead(lead);
  } else {
    controller.prepareCreateLead();
  }

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF101725),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      side: BorderSide(color: Color(0xFF1E293B), width: 1),
    ),
    builder: (_) => _LeadFormSheet(controller: controller),
  );
}

class _LeadFormSheet extends StatelessWidget {
  const _LeadFormSheet({required this.controller});

  final LeadAdminController controller;

  InputDecoration _decoration(
    String label, {
    String? hint,
    Widget? prefixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      isDense: true,
      labelStyle: TextStyle(color: AppColors.homeTextColor3, fontSize: 13),
      hintStyle: TextStyle(
        color: AppColors.homeTextColor3.withValues(alpha: 0.5),
        fontSize: 13,
      ),
      prefixIcon: prefixIcon,
      filled: true,
      fillColor: const Color(0xFF090D13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF1E293B)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF1E293B)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.primaryColor, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(color: AppColors.homeTextColor1, fontSize: 13.5);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * .9,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Obx(() {
                final isEdit = controller.editingLead.value != null;
                return LeadSheetTitle(
                  title: isEdit ? 'Edit Lead' : 'Create New Lead',
                  trailing: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.close_rounded,
                      color: AppColors.homeTextColor2,
                    ),
                  ),
                );
              }),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Role selector (Dropshipper vs Supplier)
                      Obx(() {
                        final currentRole = controller.formRole.value;
                        return Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF090D13),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFF1E293B)),
                          ),
                          child: Row(
                            children: [
                              for (final r in LeadOptions.roles)
                                Expanded(
                                  child: InkWell(
                                    onTap: () =>
                                        controller.formRole.value = r.value,
                                    borderRadius: BorderRadius.circular(10),
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 200,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 9,
                                      ),
                                      decoration: BoxDecoration(
                                        color: currentRole == r.value
                                            ? AppColors.primaryColor.withValues(
                                                alpha: 0.16,
                                              )
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: currentRole == r.value
                                              ? AppColors.primaryColor
                                                    .withValues(alpha: 0.6)
                                              : Colors.transparent,
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          r.label,
                                          style: TextStyle(
                                            color: currentRole == r.value
                                                ? AppColors.primaryColor
                                                : AppColors.homeTextColor3,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 12),
                      TextField(
                        controller: controller.formNameController,
                        style: style,
                        decoration: _decoration(
                          'Full Name',
                          hint: 'e.g. Tanvir Ahmed (Optional)',
                          prefixIcon: Icon(
                            Icons.person_outline_rounded,
                            size: 18,
                            color: AppColors.homeTextColor3,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: controller.formPhoneController,
                        style: style,
                        keyboardType: TextInputType.phone,
                        decoration: _decoration(
                          'Phone Number *',
                          hint: '01XXXXXXXXX',
                          prefixIcon: Icon(
                            Icons.phone_outlined,
                            size: 18,
                            color: AppColors.primaryColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: controller.formPageLinkController,
                        style: style,
                        keyboardType: TextInputType.url,
                        decoration: _decoration(
                          'Page or Website Link',
                          hint: 'facebook.com/my-shop',
                          prefixIcon: Icon(
                            Icons.link_rounded,
                            size: 18,
                            color: AppColors.homeTextColor3,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _TagPickerSection(
                        controller: controller,
                        decoration: _decoration,
                        style: style,
                      ),
                      Obx(() {
                        final isEdit = controller.editingLead.value != null;
                        if (!isEdit) return const SizedBox.shrink();
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              initialValue: controller.formStatus.value,
                              isExpanded: true,
                              dropdownColor: const Color(0xFF101725),
                              style: style,
                              decoration: _decoration('Lead Status'),
                              items: [
                                for (final s in LeadOptions.statuses)
                                  DropdownMenuItem(
                                    value: s.value,
                                    child: Text(s.label),
                                  ),
                              ],
                              onChanged: (v) {
                                if (v != null) controller.formStatus.value = v;
                              },
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              initialValue: controller.formFollowup.value,
                              isExpanded: true,
                              dropdownColor: const Color(0xFF101725),
                              style: style,
                              decoration: _decoration('Follow-up Tag'),
                              items: [
                                const DropdownMenuItem(
                                  value: '',
                                  child: Text('No Tag (Cleared)'),
                                ),
                                for (final f in LeadOptions.followups)
                                  DropdownMenuItem(
                                    value: f.value,
                                    child: Text(f.label),
                                  ),
                              ],
                              onChanged: (v) {
                                controller.formFollowup.value = v ?? '';
                              },
                            ),
                            const SizedBox(height: 12),
                            _NextCallField(
                              value: controller.formNextCall.value,
                              onChanged: (v) =>
                                  controller.formNextCall.value = v,
                            ),
                          ],
                        );
                      }),
                      const SizedBox(height: 12),
                      Obx(() {
                        final isEdit = controller.editingLead.value != null;
                        return TextField(
                          controller: controller.formNoteController,
                          style: style,
                          minLines: isEdit ? 3 : 2,
                          maxLines: 6,
                          decoration: _decoration(
                            isEdit ? 'Internal Notes' : 'Initial Note',
                            hint: isEdit
                                ? 'Conversation logs or remarks…'
                                : 'e.g. Inquired about gadget stock',
                            prefixIcon: Padding(
                              padding: const EdgeInsets.only(bottom: 24),
                              child: Icon(
                                Icons.notes_rounded,
                                size: 18,
                                color: AppColors.homeTextColor3,
                              ),
                            ),
                          ),
                        );
                      }),
                      Obx(() {
                        final error = controller.formError.value;
                        if (error == null || error.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        return Container(
                          margin: const EdgeInsets.only(top: 12),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.redTextColor.withValues(
                              alpha: 0.12,
                            ),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.redTextColor.withValues(
                                alpha: 0.4,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline_rounded,
                                size: 16,
                                color: AppColors.redTextColor,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  error,
                                  style: TextStyle(
                                    color: AppColors.redTextColor,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 16),
                child: Obx(() {
                  final saving = controller.isSaving.value;
                  final isEdit = controller.editingLead.value != null;
                  return Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primaryColor,
                          const Color(0xFF38BDF8),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryColor.withValues(alpha: 0.25),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        foregroundColor: AppColors.textColorBlack,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: saving
                          ? null
                          : () async {
                              final ok = await controller.saveLeadForm();
                              if (ok && context.mounted) {
                                Navigator.pop(context);
                              }
                            },
                      icon: saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.black,
                                ),
                              ),
                            )
                          : Icon(
                              isEdit
                                  ? Icons.save_rounded
                                  : Icons.person_add_rounded,
                              size: 20,
                            ),
                      label: Text(
                        isEdit ? 'Save Changes' : 'Create Lead',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TagPickerSection extends StatelessWidget {
  const _TagPickerSection({
    required this.controller,
    required this.decoration,
    required this.style,
  });

  final LeadAdminController controller;
  final InputDecoration Function(
    String label, {
    String? hint,
    Widget? prefixIcon,
  })
  decoration;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final adding = controller.formAddingTag.value;
      if (adding) {
        final saving = controller.formSavingTag.value;
        return Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller.newTagController,
                style: style,
                autofocus: true,
                decoration: decoration(
                  'New Tag Name',
                  hint: 'e.g. Smart Watch',
                  prefixIcon: Icon(
                    Icons.tag_rounded,
                    size: 18,
                    color: AppColors.primaryColor,
                  ),
                ),
                onSubmitted: (_) => controller.createProductTagFromForm(),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                foregroundColor: AppColors.textColorBlack,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: saving
                  ? null
                  : () => controller.createProductTagFromForm(),
              child: saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text(
                      'Add',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
            ),
            const SizedBox(width: 4),
            IconButton(
              icon: Icon(Icons.close_rounded, color: AppColors.homeTextColor3),
              onPressed: () => controller.formAddingTag.value = false,
            ),
          ],
        );
      }

      final tags = controller.tags;
      final tagId = controller.formTagId.value;
      final value = tags.any((t) => '${t.id}' == tagId) ? tagId : null;

      return Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<String?>(
              initialValue: value,
              isExpanded: true,
              dropdownColor: const Color(0xFF101725),
              style: style,
              decoration: decoration(
                'Product Tag',
                prefixIcon: Icon(
                  Icons.sell_outlined,
                  size: 18,
                  color: AppColors.homeTextColor3,
                ),
              ),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('No Product Tag'),
                ),
                for (final t in tags)
                  DropdownMenuItem<String?>(
                    value: '${t.id}',
                    child: Text(t.name),
                  ),
              ],
              onChanged: (v) => controller.formTagId.value = v,
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primaryColor,
              side: BorderSide(
                color: AppColors.primaryColor.withValues(alpha: 0.4),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => controller.formAddingTag.value = true,
            icon: const Icon(Icons.add_rounded, size: 16),
            label: const Text(
              'New Tag',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      );
    });
  }
}

class _NextCallField extends StatelessWidget {
  const _NextCallField({required this.value, required this.onChanged});

  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Next Call / Follow-up Schedule (Dhaka Time)',
          style: TextStyle(
            color: AppColors.homeTextColor3,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                backgroundColor: const Color(0xFF090D13),
                side: BorderSide(
                  color: value != null
                      ? AppColors.primaryColor
                      : const Color(0xFF1E293B),
                ),
                foregroundColor: value != null
                    ? AppColors.primaryColor
                    : AppColors.homeTextColor2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () async {
                final picked = await pickDhakaDateTime(context, value);
                if (picked != null) onChanged(picked);
              },
              icon: const Icon(Icons.event_rounded, size: 16),
              label: Text(
                value == null ? 'Pick Date & Time' : leadDateTime(value),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            for (final (label, time) in nextCallPresets())
              ActionChip(
                label: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                backgroundColor: const Color(0xFF090D13),
                side: const BorderSide(color: Color(0xFF1E293B)),
                visualDensity: VisualDensity.compact,
                onPressed: () => onChanged(time),
              ),
            if (value != null)
              TextButton.icon(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: () => onChanged(null),
                icon: Icon(
                  Icons.clear_rounded,
                  size: 14,
                  color: AppColors.redTextColor,
                ),
                label: Text(
                  'Clear',
                  style: TextStyle(color: AppColors.redTextColor, fontSize: 12),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Notes & follow-up (web: LeadNoteModal)
// ---------------------------------------------------------------------------

Future<void> showLeadNoteSheet(
  BuildContext context,
  LeadAdminController controller,
  LeadAdminModel lead,
) {
  controller.prepareNoteSheet(lead);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF101725),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      side: BorderSide(color: Color(0xFF1E293B), width: 1),
    ),
    builder: (_) => _LeadNoteSheet(controller: controller),
  );
}

class _LeadNoteSheet extends StatelessWidget {
  const _LeadNoteSheet({required this.controller});

  final LeadAdminController controller;

  String _timelineText(LeadActivityModel a) {
    final label = LeadOptions.activityLabels[a.type] ?? a.type;
    switch (a.type) {
      case 'status_changed':
        final from =
            LeadOptions.find(LeadOptions.statuses, a.fromValue)?.label ??
            (a.fromValue.isEmpty ? '—' : a.fromValue);
        final to =
            LeadOptions.find(LeadOptions.statuses, a.toValue)?.label ??
            a.toValue;
        return '$label: $from → $to';
      case 'followup_changed':
        return '$label: ${LeadOptions.find(LeadOptions.followups, a.toValue)?.label ?? 'cleared'}';
      case 'scheduled':
        return a.toValue.isEmpty
            ? 'Next call cleared'
            : '$label: ${leadDateTime(parseLeadDate(a.toValue))}';
      default:
        return label;
    }
  }

  IconData _activityIcon(String type) {
    switch (type) {
      case 'call':
        return Icons.phone_in_talk_rounded;
      case 'whatsapp':
        return Icons.chat_bubble_rounded;
      case 'status_changed':
        return Icons.sync_alt_rounded;
      case 'scheduled':
        return Icons.alarm_rounded;
      case 'note':
        return Icons.edit_note_rounded;
      case 'converted':
        return Icons.check_circle_rounded;
      default:
        return Icons.history_rounded;
    }
  }

  Color _activityColor(String type) {
    switch (type) {
      case 'call':
        return const Color(0xFF38BDF8);
      case 'whatsapp':
        return const Color(0xFF34D399);
      case 'status_changed':
        return const Color(0xFFFBBF24);
      case 'scheduled':
        return const Color(0xFFA78BFA);
      case 'note':
        return AppColors.primaryColor;
      case 'converted':
        return const Color(0xFF34D399);
      default:
        return AppColors.homeTextColor3;
    }
  }

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(
      color: AppColors.homeTextColor3,
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.3,
    );

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * .92,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LeadSheetTitle(
                title: 'Notes & Follow-up',
                trailing: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(
                    Icons.close_rounded,
                    color: AppColors.homeTextColor2,
                  ),
                ),
              ),
              Obx(() {
                final lead = controller.noteLead.value;
                if (lead == null) return const SizedBox.shrink();
                return Container(
                  margin: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF090D13),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF1E293B)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (lead.name.isNotEmpty)
                              Text(
                                lead.name,
                                style: TextStyle(
                                  color: AppColors.homeTextColor1,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                ),
                              ),
                            Row(
                              children: [
                                Text(
                                  lead.phone,
                                  style: TextStyle(
                                    color: AppColors.primaryColor,
                                    fontFamily: 'monospace',
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                InkWell(
                                  onTap: () => controller.copyText(
                                    lead.phone,
                                    'Phone number',
                                  ),
                                  child: Icon(
                                    Icons.copy_rounded,
                                    size: 14,
                                    color: AppColors.homeTextColor3,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      LeadContactButtons(
                        onCall: () =>
                            controller.makePhoneCall(lead.phone, lead),
                        onWhatsApp: () => showLeadWhatsAppTemplateSheet(
                          context,
                          controller,
                          recipientName: lead.name,
                          phone: lead.phone,
                          onOpened: () =>
                              controller.logContact(lead, 'whatsapp'),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ONE-CLICK FOLLOW-UP TAG', style: muted),
                      const SizedBox(height: 8),
                      Obx(() {
                        final currentTag = controller.noteFollowupTag.value;
                        return Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final t in LeadOptions.followups)
                              LeadPill.option(
                                t,
                                selected: currentTag == t.value,
                                onTap: () {
                                  controller.noteFollowupTag.value =
                                      currentTag == t.value ? '' : t.value;
                                },
                              ),
                          ],
                        );
                      }),
                      const SizedBox(height: 16),
                      Obx(() {
                        return _NextCallField(
                          value: controller.noteNextCall.value,
                          onChanged: (v) => controller.noteNextCall.value = v,
                        );
                      }),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Text('CONVERSATION & NOTES', style: muted),
                          ),
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primaryColor,
                              visualDensity: VisualDensity.compact,
                            ),
                            onPressed: controller.addTimestampToNote,
                            icon: const Icon(Icons.schedule_rounded, size: 14),
                            label: const Text(
                              '+ Timestamp',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      TextField(
                        controller: controller.followupNoteController,
                        minLines: 4,
                        maxLines: 8,
                        style: TextStyle(
                          color: AppColors.homeTextColor1,
                          fontSize: 13.5,
                        ),
                        decoration: InputDecoration(
                          hintText:
                              'What did the customer say? Record follow-up details…',
                          hintStyle: TextStyle(
                            color: AppColors.homeTextColor3.withValues(
                              alpha: 0.6,
                            ),
                            fontSize: 12.5,
                          ),
                          filled: true,
                          fillColor: const Color(0xFF090D13),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: AppColors.primaryColor,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text('INTERACTION TIMELINE', style: muted),
                      const SizedBox(height: 8),
                      Obx(() {
                        if (controller.isLoadingActivities.value) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(
                              child: SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                          );
                        }
                        final activities = controller.noteActivities;
                        if (activities.isEmpty) {
                          return Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFF090D13),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFF1E293B),
                              ),
                            ),
                            child: Center(
                              child: Text(
                                'No prior activities recorded for this lead.',
                                style: TextStyle(
                                  color: AppColors.homeTextColor3,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          );
                        }
                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF090D13),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFF1E293B)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (int i = 0; i < activities.length; i++) ...[
                                if (i > 0)
                                  Divider(
                                    color: const Color(0xFF1E293B),
                                    height: 16,
                                  ),
                                _ActivityTimelineItem(
                                  activity: activities[i],
                                  timelineText: _timelineText(activities[i]),
                                  icon: _activityIcon(activities[i].type),
                                  color: _activityColor(activities[i].type),
                                ),
                              ],
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 16),
                child: Obx(() {
                  final saving = controller.isSaving.value;
                  return Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primaryColor,
                          const Color(0xFF38BDF8),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryColor.withValues(alpha: 0.25),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        foregroundColor: AppColors.textColorBlack,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: saving
                          ? null
                          : () async {
                              final ok = await controller.saveFollowupNote();
                              if (ok && context.mounted) {
                                Navigator.pop(context);
                              }
                            },
                      icon: saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.black,
                                ),
                              ),
                            )
                          : const Icon(
                              Icons.check_circle_outline_rounded,
                              size: 20,
                            ),
                      label: Text(
                        saving ? 'Saving Follow-up…' : 'Save Follow-up Details',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActivityTimelineItem extends StatelessWidget {
  const _ActivityTimelineItem({
    required this.activity,
    required this.timelineText,
    required this.icon,
    required this.color,
  });

  final LeadActivityModel activity;
  final String timelineText;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            shape: BoxShape.circle,
            border: Border.all(color: color.withValues(alpha: 0.4)),
          ),
          child: Icon(icon, size: 12, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    leadDateTime(activity.createdAt),
                    style: TextStyle(
                      color: AppColors.homeTextColor3,
                      fontSize: 11,
                      fontFamily: 'monospace',
                    ),
                  ),
                  if (activity.adminName.isNotEmpty) ...[
                    Text(
                      ' · ',
                      style: TextStyle(color: AppColors.homeTextColor3),
                    ),
                    Text(
                      activity.adminName,
                      style: TextStyle(
                        color: AppColors.accentViolet,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Text(
                timelineText,
                style: TextStyle(
                  color: AppColors.homeTextColor1,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (activity.type == 'note' && activity.note.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF101725),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF1E293B)),
                  ),
                  child: Text(
                    '“${activity.note}”',
                    style: TextStyle(
                      color: AppColors.homeTextColor2,
                      fontSize: 11.5,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Shared Contact Action Buttons
// ---------------------------------------------------------------------------

class LeadContactButtons extends StatelessWidget {
  const LeadContactButtons({
    super.key,
    required this.onCall,
    required this.onWhatsApp,
  });

  final VoidCallback onCall;
  final VoidCallback onWhatsApp;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ContactCyberButton(
          icon: Icons.phone_in_talk_rounded,
          label: 'Call',
          color: const Color(0xFF38BDF8), // Cyan
          onTap: onCall,
        ),
        const SizedBox(width: 8),
        _ContactCyberButton(
          icon: Icons.chat_bubble_rounded,
          label: 'WhatsApp',
          color: const Color(0xFF34D399), // Emerald
          onTap: onWhatsApp,
        ),
      ],
    );
  }
}

class _ContactCyberButton extends StatelessWidget {
  const _ContactCyberButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: color.withValues(alpha: 0.35), width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet listing options; returns the picked value ('' = all).
Future<String?> pickLeadOption(
  BuildContext context, {
  required String title,
  required String current,
  required List<(String, String)> options,
  String allLabel = 'All',
  bool includeAll = true,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF101725),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      side: BorderSide(color: Color(0xFF1E293B), width: 1),
    ),
    builder: (sheetContext) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(sheetContext).size.height * .7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LeadSheetTitle(
              title: title,
              trailing: IconButton(
                onPressed: () => Navigator.pop(sheetContext),
                icon: Icon(
                  Icons.close_rounded,
                  color: AppColors.homeTextColor2,
                ),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                children: [
                  for (final (value, label) in [
                    if (includeAll) ('', allLabel),
                    ...options,
                  ])
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 2),
                      decoration: BoxDecoration(
                        color: value == current
                            ? AppColors.primaryColor.withValues(alpha: 0.12)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ListTile(
                        dense: true,
                        title: Text(
                          label,
                          style: TextStyle(
                            color: value == current
                                ? AppColors.primaryColor
                                : AppColors.homeTextColor1,
                            fontWeight: value == current
                                ? FontWeight.w700
                                : FontWeight.w500,
                            fontSize: 13.5,
                          ),
                        ),
                        trailing: value == current
                            ? Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.primaryColor,
                                size: 20,
                              )
                            : null,
                        onTap: () => Navigator.pop(sheetContext, value),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
