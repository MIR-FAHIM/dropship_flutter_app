import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../lead_admin/view/lead_admin_helpers.dart'
    show dhakaToday, showLeadSnack;
import '../controller/activity_report_controller.dart';
import '../model/activity_report.dart';
import '../model/activity_text.dart';
import 'activity_points_card.dart';
import 'activity_sheets.dart';
import 'activity_style.dart';

/// Admin → Reports & Analytics → Activity Report, like the web's page: who is
/// doing what by day, week and month. Loads again every time it is opened.
class ActivityReportView extends GetView<ActivityReportController> {
  const ActivityReportView({super.key});

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.backgroundColor,
    child: GetBuilder<ActivityReportController>(
      initState: (_) => controller.open(),
      builder: (_) => RefreshIndicator(
        onRefresh: controller.refreshAll,
        color: AppColors.primaryColor,
        backgroundColor: activityCardBg,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 32),
          children: [
            _Top(controller: controller),
            const SizedBox(height: 12),
            _PeriodBar(controller: controller),
            const SizedBox(height: 12),
            _Summary(controller: controller),
            ActivityPointsCard(controller: controller),
            _Lines(controller: controller),
            Obx(
              () => Text(
                controller.text.pick(
                  'সময় বাংলাদেশ সময় অনুযায়ী; সপ্তাহ শনিবার থেকে শুরু। '
                      'টিম মেম্বাররা পয়েন্ট পান না।',
                  'Times are Bangladesh time; weeks start on Saturday. '
                      'Team members give no points.',
                ),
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
    ),
  );
}

/// Language and copy.
class _Top extends StatelessWidget {
  const _Top({required this.controller});

  final ActivityReportController controller;

  Future<void> _copy() async {
    final report = controller.report.value;
    if (report == null) return;
    final t = controller.text;
    await Clipboard.setData(
      ClipboardData(
        text: t.plainReport(report, hideZero: controller.hideZero.value),
      ),
    );
    showLeadSnack(t.pick('রিপোর্ট কপি হয়েছে', 'Report copied'));
  }

  @override
  Widget build(BuildContext context) => Obx(() {
    final t = controller.text;
    return Row(
      children: [
        Expanded(
          child: ActivityChoice<bool>(
            options: const {true: 'বাংলা', false: 'English'},
            value: controller.bangla.value,
            onChanged: (value) => controller.bangla.value = value,
          ),
        ),
        const SizedBox(width: 10),
        OutlinedButton.icon(
          onPressed: controller.report.value == null ? null : _copy,
          icon: const Icon(Icons.copy_rounded, size: 16),
          label: Text(t.pick('কপি', 'Copy')),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.homeTextColor1,
            side: const BorderSide(color: activityBorder),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        ),
      ],
    );
  });
}

class _PeriodBar extends StatelessWidget {
  const _PeriodBar({required this.controller});

  final ActivityReportController controller;

  Future<void> _pickDay(BuildContext context) async {
    final day = await showDatePicker(
      context: context,
      initialDate: controller.date.value,
      firstDate: DateTime(2024),
      lastDate: dhakaToday(),
    );
    if (day != null) controller.setDate(day);
  }

  @override
  Widget build(BuildContext context) => Obx(() {
    final t = controller.text;
    final period = controller.period.value;
    final date = controller.date.value;
    final start = startOfPeriod(date, period);
    final label = switch (period) {
      'month' => t.monthOf(start),
      'week' =>
        '${t.shortDay(start)} – '
            '${t.shortDay(DateTime(start.year, start.month, start.day + 6))}',
      _ => t.longDay(date),
    };
    return Column(
      children: [
        ActivityChoice<String>(
          options: {
            for (final MapEntry(:key, :value) in activityPeriods.entries)
              key: t.of(value),
          },
          value: period,
          onChanged: controller.setPeriod,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            IconButton(
              tooltip: t.pick('আগের', 'Previous'),
              onPressed: () => controller.move(-1),
              icon: Icon(
                Icons.chevron_left_rounded,
                color: AppColors.homeTextColor1,
              ),
            ),
            Expanded(
              child: TextButton.icon(
                onPressed: () => _pickDay(context),
                icon: const Icon(Icons.calendar_month_rounded, size: 18),
                label: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.homeTextColor1,
                ),
              ),
            ),
            if (!controller.running)
              TextButton(
                onPressed: () => controller.setDate(dhakaToday()),
                child: Text(t.pick('আজ', 'Today')),
              ),
            IconButton(
              tooltip: t.pick('পরের', 'Next'),
              onPressed: controller.canGoNext ? () => controller.move(1) : null,
              icon: Icon(
                Icons.chevron_right_rounded,
                color: controller.canGoNext
                    ? AppColors.homeTextColor1
                    : AppColors.homeTextColor3.withValues(alpha: .4),
              ),
            ),
          ],
        ),
      ],
    );
  });
}

/// What to know first, and what needs a look.
class _Summary extends StatelessWidget {
  const _Summary({required this.controller});

  final ActivityReportController controller;

  @override
  Widget build(BuildContext context) => Obx(() {
    final t = controller.text;
    final report = controller.report.value;
    final before = controller.before.value;
    if (report == null) return const SizedBox.shrink();
    final problems = [
      for (final key in activityFailures)
        if (report.line(key) case final line? when line.events > 0) line,
    ];
    return Column(
      children: [
        if (before != null && before.period == report.period)
          ActivityCard(
            border: AppColors.primaryColor.withValues(alpha: .35),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Title(
                  icon: Icons.auto_awesome_rounded,
                  color: AppColors.primaryColor,
                  text: t.pick('এক নজরে', 'At a glance'),
                ),
                for (final (mood, line) in activitySummary(
                  report,
                  before,
                  t,
                  running: controller.running,
                ))
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          switch (mood) {
                            ActivityMood.good => Icons.trending_up_rounded,
                            ActivityMood.bad => Icons.trending_down_rounded,
                            ActivityMood.plain => Icons.trending_flat_rounded,
                          },
                          size: 18,
                          color: switch (mood) {
                            ActivityMood.good => AppColors.greenTextColor,
                            ActivityMood.bad => AppColors.redTextColor,
                            ActivityMood.plain => AppColors.homeTextColor3,
                          },
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            line,
                            style: TextStyle(
                              color: AppColors.homeTextColor1,
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        if (problems.isNotEmpty)
          ActivityCard(
            border: AppColors.redTextColor.withValues(alpha: .35),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Title(
                  icon: Icons.priority_high_rounded,
                  color: AppColors.redTextColor,
                  text: t.pick('নজর দিন', 'Needs a look'),
                ),
                for (final line in problems)
                  _LineRow(controller: controller, line: line),
              ],
            ),
          ),
      ],
    );
  });
}

class _Title extends StatelessWidget {
  const _Title({required this.icon, required this.color, required this.text});

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 18, color: color),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          text,
          style: TextStyle(
            color: AppColors.homeTextColor1,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    ],
  );
}

/// Every activity, section by section.
class _Lines extends StatelessWidget {
  const _Lines({required this.controller});

  final ActivityReportController controller;

  @override
  Widget build(BuildContext context) => Obx(() {
    final t = controller.text;
    final report = controller.report.value;
    if (report == null) {
      return ActivityCard(
        child: controller.error.value == null
            ? activityLoading
            : ActivityRetry(
                message:
                    '${t.pick('রিপোর্ট আনা যায়নি।', "Couldn't load the report.")}\n${controller.error.value}',
                text: t,
                onRetry: controller.loadReport,
              ),
      );
    }
    final hideZero = controller.hideZero.value;
    final sections = {
      for (final key in activitySections.keys)
        key: report.lines
            .where((l) => l.section == key && (!hideZero || l.events > 0))
            .toList(),
    }..removeWhere((_, lines) => lines.isEmpty);
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 150),
      opacity: controller.isLoading.value ? .5 : 1,
      child: Column(
        children: [
          ActivityCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.periodTitle(report),
                  style: TextStyle(
                    color: AppColors.homeTextColor1,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  t.pick(
                    'মোট ${t.number(report.points)} পয়েন্ট। যেকোনো লাইনে চাপ দিয়ে দেখুন কারা করেছে।',
                    '${t.number(report.points)} points in total. Tap a line to see who did it.',
                  ),
                  style: TextStyle(
                    color: AppColors.homeTextColor3,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
                SwitchListTile(
                  value: hideZero,
                  onChanged: (value) => controller.hideZero.value = value,
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(
                    t.pick('শূন্য লাইন লুকান', 'Hide zero lines'),
                    style: TextStyle(
                      color: AppColors.homeTextColor2,
                      fontSize: 13,
                    ),
                  ),
                ),
                if (sections.isEmpty)
                  Text(
                    t.pick('এখনো কোনো অ্যাক্টিভিটি নেই।', 'No activity yet.'),
                    style: TextStyle(
                      color: AppColors.homeTextColor3,
                      fontSize: 13,
                    ),
                  ),
              ],
            ),
          ),
          for (final MapEntry(:key, value: lines) in sections.entries)
            ActivityCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Title(
                    icon: activitySectionIcon(key),
                    color: activitySectionColor(key),
                    text: t.of(activitySections[key]),
                  ),
                  for (final line in lines)
                    _LineRow(controller: controller, line: line),
                ],
              ),
            ),
        ],
      ),
    );
  });
}

class _LineRow extends StatelessWidget {
  const _LineRow({required this.controller, required this.line});

  final ActivityReportController controller;
  final ActivityLine line;

  @override
  Widget build(BuildContext context) {
    final t = controller.text;
    final isZero = line.events == 0;
    final isFailure = activityFailures.contains(line.key);
    final report = controller.report.value;
    final before = controller.before.value;
    final old = before?.period == report?.period
        ? before?.line(line.key)?.events
        : null;
    final change = old == null || controller.running
        ? null
        : changePercent(line.events, old);
    final good = change == null || change == 0
        ? null
        : (change > 0) != isFailure;
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      // While another period loads, this line is still the old one.
      onTap: isZero || controller.isLoading.value
          ? null
          : () => showActivityPeopleSheet(context, controller, line),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ActivitySentence(
                    text: t.sentence(line),
                    isFailure: isFailure,
                    isZero: isZero,
                  ),
                  if (old != null || line.points > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Wrap(
                        spacing: 10,
                        children: [
                          if (line.points > 0)
                            Text(
                              '+${t.number(line.points)} ${t.pick('পয়েন্ট', 'pts')}',
                              style: TextStyle(
                                color: AppColors.golden,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          if (old != null)
                            Text(
                              '${t.before(report!.period)}: ${t.number(old)}'
                              '${change == null || change == 0 ? '' : ' (${change > 0 ? '▲' : '▼'} ${t.number(change.abs())}%)'}',
                              style: TextStyle(
                                color: good == null
                                    ? AppColors.homeTextColor3
                                    : good
                                    ? AppColors.greenTextColor
                                    : AppColors.redTextColor,
                                fontSize: 11.5,
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            if (!isZero)
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.homeTextColor3,
              ),
          ],
        ),
      ),
    );
  }
}
