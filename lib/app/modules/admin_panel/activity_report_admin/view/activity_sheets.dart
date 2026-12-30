import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../lead_admin/view/lead_admin_helpers.dart'
    show launchLeadUri, showLeadSnack, telUriFor;
import '../../wa_template_admin/view/wa_template_send_sheet.dart';
import '../controller/activity_report_controller.dart';
import '../model/activity_report.dart';
import '../model/activity_text.dart';
import 'activity_style.dart';

Future<void> _sheet(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: activityCardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: activityBorder),
      ),
      builder: (context) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .85,
        ),
        child: SafeArea(top: false, child: builder(context)),
      ),
    );

/// Who did one activity, with a call and a WhatsApp button.
Future<void> showActivityPeopleSheet(
  BuildContext context,
  ActivityReportController report,
  ActivityLine line,
) {
  final tag = 'activity-people-${DateTime.now().microsecondsSinceEpoch}';
  final controller = Get.put(ActivityPeopleController(report, line), tag: tag);
  return _sheet(
    context,
    (_) => _PeopleSheet(controller: controller),
  ).whenComplete(() => Get.delete<ActivityPeopleController>(tag: tag));
}

/// How many points each activity gives.
Future<void> showActivityPointsSheet(
  BuildContext context,
  ActivityReportController report,
  List<ActivityPointRule> table,
) {
  final tag = 'activity-points-${DateTime.now().microsecondsSinceEpoch}';
  final controller = Get.put(ActivityPointsController(report, table), tag: tag);
  return _sheet(
    context,
    (_) => _PointsSheet(controller: controller),
  ).whenComplete(() => Get.delete<ActivityPointsController>(tag: tag));
}

class _Head extends StatelessWidget {
  const _Head({required this.title, required this.note, required this.text});

  final Widget title;
  final String note;
  final ActivityText text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 14, 6, 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              title,
              if (note.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    note,
                    style: TextStyle(
                      color: AppColors.homeTextColor3,
                      fontSize: 11.5,
                      height: 1.4,
                    ),
                  ),
                ),
            ],
          ),
        ),
        IconButton(
          tooltip: text.pick('বন্ধ করুন', 'Close'),
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(Icons.close_rounded, color: AppColors.homeTextColor3),
        ),
      ],
    ),
  );
}

class _PeopleSheet extends StatelessWidget {
  const _PeopleSheet({required this.controller});

  final ActivityPeopleController controller;

  String _pointsNote(ActivityText t, ActivityLine line) {
    if (line.pointsEach == 0) return '';
    final each = t.number(line.pointsEach);
    final limit = line.dailyLimit;
    return t.pick(
      'প্রতিবার $each পয়েন্ট${limit == null ? '' : ', একজনের দিনে সর্বোচ্চ ${t.number(limit)} বার গোনা হয়'}।',
      '$each ${line.pointsEach == 1 ? 'point' : 'points'} each time${limit == null ? '' : ', at most $limit per person per day'}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = controller.text;
    final line = controller.line;
    return Obx(() {
      final people = controller.people.value;
      final types = controller.types;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Head(
            title: ActivitySentence(
              text: t.sentence(line),
              isFailure: activityFailures.contains(line.key),
            ),
            note: _pointsNote(t, line),
            text: t,
          ),
          if (types.length > 1)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  for (final type in ['', ...types])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(
                          type.isEmpty
                              ? t.pick('সবাই', 'All')
                              : t.type(type, many: true),
                        ),
                        labelStyle: TextStyle(
                          color: controller.userType.value == type
                              ? Colors.white
                              : AppColors.homeTextColor2,
                          fontSize: 12,
                        ),
                        selected: controller.userType.value == type,
                        showCheckmark: false,
                        selectedColor: activityBlue,
                        backgroundColor: activityFieldBg,
                        side: const BorderSide(color: activityBorder),
                        onSelected: (_) => controller.choose(type),
                      ),
                    ),
                ],
              ),
            ),
          if (controller.failed.value)
            ActivityRetry(
              message: t.pick('তালিকা আনা যায়নি', "Couldn't load the list"),
              text: t,
              onRetry: controller.load,
            )
          else if (people == null)
            activityLoading
          else if (people.rows.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  t.pick('কেউ নেই', 'No one'),
                  style: TextStyle(color: AppColors.homeTextColor3),
                ),
              ),
            )
          else
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(16, 8, 8, 20),
                itemCount: people.rows.length + (people.truncated ? 1 : 0),
                separatorBuilder: (_, _) =>
                    const Divider(height: 1, color: activityBorder),
                itemBuilder: (_, i) => i == people.rows.length
                    ? Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          t.pick(
                            'প্রথম ২০০ জন দেখানো হচ্ছে',
                            'Showing the first 200',
                          ),
                          style: TextStyle(
                            color: AppColors.homeTextColor3,
                            fontSize: 12,
                          ),
                        ),
                      )
                    : _PersonRow(
                        person: people.rows[i],
                        text: t,
                        isLead: line.key.endsWith('_leads'),
                      ),
              ),
            ),
        ],
      );
    });
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({
    required this.person,
    required this.text,
    required this.isLead,
  });

  final ActivityPerson person;
  final ActivityText text;
  final bool isLead;

  @override
  Widget build(BuildContext context) {
    final t = text;
    final p = person;
    final known = p.userId != null;
    final title = known
        ? (p.name.isEmpty ? '#${p.userId}' : p.name)
        : (p.detail.isEmpty ? t.type('guest') : p.detail);
    final contact = [p.phone, p.email].where((s) => s.isNotEmpty).join(' · ');
    final muted = TextStyle(color: AppColors.homeTextColor3, fontSize: 11.5);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.homeTextColor1,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  [
                    !known && isLead
                        ? t.pick('লিড', 'lead')
                        : t.type(p.userType),
                    t.pick(
                      '${t.number(p.times)} বার',
                      '${t.number(p.times)} ${p.times == 1 ? 'time' : 'times'}',
                    ),
                    t.time(p.lastAt),
                  ].join(' · '),
                  style: muted.copyWith(color: AppColors.homeTextColor2),
                ),
                if (contact.isNotEmpty)
                  Text(
                    contact,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                if (known && p.detail.isNotEmpty)
                  Text(
                    p.detail,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
              ],
            ),
          ),
          // The team does not need to be contacted from a report.
          if (known && p.phone.isNotEmpty && p.userType != 'admin') ...[
            IconButton(
              tooltip: t.pick('কল করুন', 'Call'),
              onPressed: () => launchLeadUri(telUriFor(p.phone)),
              icon: Icon(
                Icons.phone_rounded,
                size: 20,
                color: AppColors.accentBlue,
              ),
            ),
            IconButton(
              tooltip: 'WhatsApp',
              onPressed: () => showWaTemplateSendSheet(
                context,
                targetType: 'user',
                targetId: p.userId,
                phone: p.phone,
                name: p.name,
              ),
              icon: const Icon(
                Icons.chat_rounded,
                size: 20,
                color: Color(0xFF25D366),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PointsSheet extends StatelessWidget {
  const _PointsSheet({required this.controller});

  final ActivityPointsController controller;

  Future<void> _save(BuildContext context) async {
    final t = controller.text;
    final navigator = Navigator.of(context);
    final error = await controller.save();
    if (error == null && navigator.mounted) navigator.pop();
    showLeadSnack(
      error ??
          t.pick(
            'পয়েন্ট সেভ হয়েছে, সব দিন নতুন করে গোনা হলো',
            'Points saved. Every day is counted again.',
          ),
      error: error != null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = controller.text;
    return Obx(() {
      final saving = controller.isSaving.value;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Head(
            title: Text(
              t.pick('কোন কাজে কত পয়েন্ট', 'Points for each activity'),
              style: TextStyle(
                color: AppColors.homeTextColor1,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            note: t.pick(
              '০ দিলে সেই কাজের পয়েন্ট নেই। বদলালে আগের দিনগুলোও নতুন পয়েন্টে গোনা হবে, ওয়েবসাইটেও।',
              '0 means no points. A change also counts past days again, on the website too.',
            ),
            text: t,
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final MapEntry(key: section, value: title)
                    in activitySections.entries) ...[
                  if (controller.rules.any((r) => r.section == section))
                    Padding(
                      padding: const EdgeInsets.only(top: 12, bottom: 2),
                      child: Text(
                        t.of(title),
                        style: TextStyle(
                          color: activitySectionColor(section),
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  for (final rule in controller.rules)
                    if (rule.section == section) _rule(t, rule, saving),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: saving ? null : controller.startAgain,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.homeTextColor1,
                      side: const BorderSide(color: activityBorder),
                    ),
                    child: Text(t.pick('শুরুর পয়েন্ট', 'Starting points')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: saving || !controller.changed
                        ? null
                        : () => _save(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: activityBlue,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(
                      saving
                          ? t.pick('সেভ হচ্ছে…', 'Saving…')
                          : t.pick('সেভ করুন', 'Save'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _rule(ActivityText t, ActivityPointRule rule, bool saving) {
    final value = controller.values[rule.key] ?? 0;
    final limit = rule.dailyLimit;
    IconButton step(int by, IconData icon, String label) => IconButton(
      tooltip: '$label: ${t.name(rule.key)}',
      visualDensity: VisualDensity.compact,
      onPressed:
          saving || value + by < 0 || value + by > ActivityPointsController.most
          ? null
          : () => controller.add(rule.key, by),
      icon: Icon(icon, size: 22),
      color: activityBlue,
      disabledColor: activityBorder,
    );
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t.name(rule.key),
                style: TextStyle(color: AppColors.homeTextColor1, fontSize: 13),
              ),
              if (limit != null)
                Text(
                  t.pick(
                    'একজনের দিনে সর্বোচ্চ ${t.number(limit)} বার',
                    'max $limit per person a day',
                  ),
                  style: TextStyle(
                    color: AppColors.homeTextColor3,
                    fontSize: 11,
                  ),
                ),
            ],
          ),
        ),
        step(-1, Icons.remove_circle_outline_rounded, t.pick('কমান', 'Less')),
        SizedBox(
          width: 32,
          child: Text(
            t.number(value),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: value == rule.points
                  ? AppColors.homeTextColor1
                  : AppColors.golden,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        step(1, Icons.add_circle_outline_rounded, t.pick('বাড়ান', 'More')),
      ],
    );
  }
}
