import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../controller/activity_report_controller.dart';
import '../model/activity_report.dart';
import '../model/activity_text.dart';
import 'activity_sheets.dart';
import 'activity_style.dart';

/// Which day was better? One total for every day; a tap opens that day.
class ActivityPointsCard extends StatelessWidget {
  const ActivityPointsCard({super.key, required this.controller});

  final ActivityReportController controller;

  @override
  Widget build(BuildContext context) => ActivityCard(
    child: Obx(() {
      final t = controller.text;
      final points = controller.points.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.pick('প্রতিদিনের মোট পয়েন্ট', 'Total points per day'),
            style: TextStyle(
              color: AppColors.homeTextColor1,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            t.pick(
              'পয়েন্ট যত বেশি, দিনটা তত ভালো। কোনো দিনে চাপ দিলে সেই দিনের রিপোর্ট খুলবে।',
              'More points, better day. Tap a day to open its report.',
            ),
            style: TextStyle(
              color: AppColors.homeTextColor3,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          ActivityChoice<int>(
            options: {
              for (final days in ActivityReportController.ranges)
                days: '${t.number(days)} ${t.pick('দিন', 'days')}',
            },
            value: controller.range.value,
            onChanged: controller.setRange,
          ),
          const SizedBox(height: 12),
          if (controller.pointsError.value != null)
            ActivityRetry(
              message:
                  '${t.pick('পয়েন্ট আনা যায়নি।', "Couldn't load the points.")}\n${controller.pointsError.value}',
              text: t,
              onRetry: controller.loadPoints,
            )
          else if (points == null)
            activityLoading
          else
            AnimatedOpacity(
              duration: const Duration(milliseconds: 150),
              opacity: controller.isLoadingPoints.value ? .5 : 1,
              child: _Points(controller: controller, points: points, text: t),
            ),
        ],
      );
    }),
  );
}

class _Points extends StatelessWidget {
  const _Points({
    required this.controller,
    required this.points,
    required this.text,
  });

  final ActivityReportController controller;
  final ActivityPoints points;
  final ActivityText text;

  @override
  Widget build(BuildContext context) => Obx(() {
    final t = text;
    final today = points.day(points.today);
    final now = DateTime.tryParse(points.today);
    final yesterday = now == null
        ? null
        : points.days
              .where(
                (d) => DateTime.tryParse(d.day) == shiftPeriod(now, 'day', -1),
              )
              .firstOrNull;
    final best = points.best;
    final average = points.average;
    final selected = controller.period.value == 'day'
        ? controller.dateText
        : null;
    final shown =
        points.day(controller.pointedDay.value) ??
        points.day(selected) ??
        today;
    final tiles = [
      (
        t.pick('আজ (এখন পর্যন্ত)', 'Today so far'),
        today?.points ?? 0,
        t.pick(
          '${t.number(today?.people ?? 0)} জন সক্রিয়',
          '${t.number(today?.people ?? 0)} active',
        ),
      ),
      (
        t.pick('গতকাল', 'Yesterday'),
        yesterday?.points ?? 0,
        yesterday == null ? '—' : t.againstAverage(yesterday.points, average),
      ),
      (
        t.pick('সেরা দিন', 'Best day'),
        best?.points ?? 0,
        best == null ? '—' : t.shortDay(DateTime.parse(best.day)),
      ),
      (
        t.pick('দিনে গড়', 'Average per day'),
        average,
        t.pick('আজ বাদে', 'without today'),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final row in [tiles.sublist(0, 2), tiles.sublist(2)])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, (label, value, note)) in row.indexed) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(child: _tile(label, t.number(value), note)),
                  ],
                ],
              ),
            ),
          ),
        const SizedBox(height: 4),
        if (controller.showDays.value)
          SizedBox(
            height: 320,
            child: ListView.builder(
              primary: false,
              itemCount: points.days.length,
              itemBuilder: (_, i) =>
                  _dayRow(points.days[points.days.length - 1 - i], selected),
            ),
          )
        else ...[
          _Bars(
            controller: controller,
            points: points,
            selected: selected,
            pointed: controller.pointedDay.value,
            text: t,
          ),
          if (shown != null) _dayDetails(shown, average),
        ],
        if (points.visitsSince.compareTo(points.from) > 0)
          if (DateTime.tryParse(points.visitsSince) case final since?)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: _small(
                t.pick(
                  'ওয়েবসাইট ভিজিটর ও কার্টের পুরো হিসাব ${t.shortDay(since)} থেকে শুরু, তাই তার আগের দিনে পয়েন্ট কিছুটা কম।',
                  'Visitors and all cart adds are counted from ${t.shortDay(since)}, so earlier days show a little less.',
                ),
              ),
            ),
        Wrap(
          spacing: 4,
          children: [
            TextButton.icon(
              onPressed: controller.showDays.toggle,
              icon: Icon(
                controller.showDays.value
                    ? Icons.bar_chart_rounded
                    : Icons.table_rows_rounded,
                size: 18,
              ),
              label: Text(
                controller.showDays.value
                    ? t.pick('চার্ট', 'Chart')
                    : t.pick('দিনের তালিকা', 'List of days'),
              ),
            ),
            TextButton.icon(
              onPressed: () =>
                  showActivityPointsSheet(context, controller, points.table),
              icon: const Icon(Icons.tune_rounded, size: 18),
              label: Text(t.pick('পয়েন্ট ঠিক করুন', 'Set points')),
            ),
          ],
        ),
      ],
    );
  });

  Text _small(String value) => Text(
    value,
    style: TextStyle(
      color: AppColors.homeTextColor3,
      fontSize: 11.5,
      height: 1.4,
    ),
  );

  Widget _tile(String label, String value, String note) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: activityFieldBg,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: activityBorder),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _small(label),
        Text(
          value,
          style: TextStyle(
            color: AppColors.homeTextColor1,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        _small(note),
      ],
    ),
  );

  String _counts(ActivityDay d) => text.pick(
    '${text.number(d.people)} জন সক্রিয় · ${text.number(d.orders)}টি অর্ডার · ${text.number(d.registrations)} জন রেজিস্ট্রেশন',
    '${text.number(d.people)} active · ${text.number(d.orders)} orders · ${text.number(d.registrations)} registered',
  );

  String _top(ActivityDay d, int count) => [
    for (final MapEntry(:key, :value) in d.top(count))
      '${text.name(key)} ${text.number(value)}',
  ].join(' · ');

  Widget _dayDetails(ActivityDay d, int average) {
    final compare = d.day == points.today
        ? ''
        : text.againstAverage(d.points, average);
    final top = _top(d, 4);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: activityFieldBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${text.longDay(DateTime.parse(d.day))}: '
            '${text.number(d.points)} ${text.pick('পয়েন্ট', 'points')}'
            '${compare.isEmpty ? '' : ' · $compare'}',
            style: TextStyle(
              color: AppColors.homeTextColor1,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          _small(_counts(d)),
          if (top.isNotEmpty) _small(top),
        ],
      ),
    );
  }

  Widget _dayRow(ActivityDay d, String? selected) => InkWell(
    onTap: () => controller.openDay(d.day),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
      decoration: BoxDecoration(
        color: d.day == selected ? activityBlue.withValues(alpha: .15) : null,
        border: const Border(bottom: BorderSide(color: activityBorder)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text.longDay(DateTime.parse(d.day)),
                  style: TextStyle(
                    color: AppColors.homeTextColor1,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                _small(_counts(d)),
                if (d.activities.isNotEmpty) _small(_top(d, 2)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            text.number(d.points),
            style: TextStyle(
              color: AppColors.golden,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    ),
  );
}

/// One bar for each day. Slide a finger over it to read a day, tap to open it.
class _Bars extends StatelessWidget {
  const _Bars({
    required this.controller,
    required this.points,
    required this.selected,
    required this.pointed,
    required this.text,
  });

  static const _height = 130.0;

  final ActivityReportController controller;
  final ActivityPoints points;
  final String? selected;
  final String? pointed;
  final ActivityText text;

  @override
  Widget build(BuildContext context) {
    final days = points.days;
    if (days.isEmpty) return const SizedBox.shrink();
    final most = points.best?.points ?? 1;
    final small = TextStyle(color: AppColors.homeTextColor3, fontSize: 10.5);
    return LayoutBuilder(
      builder: (context, box) {
        String dayAt(Offset at) =>
            days[(at.dx / box.maxWidth * days.length).floor().clamp(
                  0,
                  days.length - 1,
                )]
                .day;
        return Semantics(
          label: text.pick(
            'প্রতিদিনের পয়েন্টের চার্ট',
            'Chart of points per day',
          ),
          child: Column(
            children: [
              GestureDetector(
                key: const ValueKey('activity-bars'),
                behavior: HitTestBehavior.opaque,
                onTapUp: (tap) => controller.openDay(dayAt(tap.localPosition)),
                onHorizontalDragUpdate: (drag) =>
                    controller.pointedDay.value = dayAt(drag.localPosition),
                child: SizedBox(
                  height: _height,
                  child: Stack(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (final d in days)
                            Expanded(
                              child: Container(
                                height: d.points == 0
                                    ? 0
                                    : (d.points / most * _height).clamp(
                                        2,
                                        _height,
                                      ),
                                margin: EdgeInsets.symmetric(
                                  horizontal: days.length > 45 ? .5 : 1,
                                ),
                                decoration: BoxDecoration(
                                  color: d.day == pointed
                                      ? Colors.white
                                      : d.day == selected
                                      ? AppColors.golden
                                      : d.day == points.today
                                      ? activityBlue.withValues(alpha: .5)
                                      : activityBlue,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(3),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: points.average / most * _height,
                        child: Container(
                          height: 1,
                          color: AppColors.homeTextColor2.withValues(alpha: .6),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 6, color: activityBorder),
              Row(
                children: [
                  for (final (i, align) in [
                    (0, TextAlign.left),
                    (days.length ~/ 2, TextAlign.center),
                    (days.length - 1, TextAlign.right),
                  ])
                    Expanded(
                      child: Text(
                        text.shortDay(DateTime.parse(days[i].day)),
                        textAlign: align,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: small,
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
