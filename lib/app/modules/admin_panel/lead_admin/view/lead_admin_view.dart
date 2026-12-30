import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../controller/lead_admin_controller.dart';
import '../model/lead_admin_model.dart';
import 'lead_admin_helpers.dart';
import 'lead_admin_sheets.dart';
import '../../dropshipper_admin/view/welcome_message_sheet.dart';
import '../../wa_template_admin/view/wa_template_send_sheet.dart';

/// Lead Manager — the elevated dark-mode version of `/admin-panel/leads/manage`.
class LeadAdminView extends GetView<LeadAdminController> {
  const LeadAdminView({super.key});

  @override
  Widget build(BuildContext context) {
    controller.ensureLoaded();
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          // Ambient Cyber Canvas Background
          Positioned.fill(
            child: CustomPaint(painter: _LeadAmbientGridPainter()),
          ),

          // Main Scrollable Area
          Obx(
            () => RefreshIndicator(
              onRefresh: controller.refreshAll,
              color: AppColors.primaryColor,
              backgroundColor: const Color(0xFF101725),
              child: CustomScrollView(
                controller: controller.scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(child: _StatCards(controller: controller)),
                  SliverToBoxAdapter(
                    child: _TodayStrip(controller: controller),
                  ),
                  SliverToBoxAdapter(
                    child: _SearchField(controller: controller),
                  ),
                  SliverToBoxAdapter(child: _FilterRow(controller: controller)),
                  SliverToBoxAdapter(child: _CountRow(controller: controller)),
                  ..._listSlivers(context),
                  SliverToBoxAdapter(
                    child: _Pagination(controller: controller),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 96)),
                ],
              ),
            ),
          ),

          // Glowing Floating Action Button
          Positioned(
            right: 18,
            bottom: 20,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  colors: [AppColors.primaryColor, const Color(0xFF38BDF8)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryColor.withValues(alpha: 0.35),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => showLeadFormSheet(context, controller),
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 13,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.person_add_alt_1_rounded,
                          color: AppColors.textColorBlack,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'New Lead',
                          style: TextStyle(
                            color: AppColors.textColorBlack,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _listSlivers(BuildContext context) {
    if (controller.isLoading.value && controller.leads.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(56),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(
                    color: AppColors.primaryColor,
                    strokeWidth: 2.5,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Loading leads…',
                    style: TextStyle(
                      color: AppColors.homeTextColor3,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ];
    }
    if (controller.errorMessage.value != null && controller.leads.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF101725),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.redTextColor.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    size: 36,
                    color: AppColors.redTextColor,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    controller.errorMessage.value!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.homeTextColor1,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      foregroundColor: AppColors.textColorBlack,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: controller.loadLeads,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text(
                      'Try Again',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ];
    }
    if (controller.leads.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: const Color(0xFF101725),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFF1E293B)),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.person_search_rounded,
                      size: 40,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    controller.hasFilters
                        ? 'No Matching Leads'
                        : 'No Leads Found',
                    style: TextStyle(
                      color: AppColors.homeTextColor1,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    controller.hasFilters
                        ? 'Try clearing your filters or search keywords to view available leads.'
                        : 'No leads collected yet. Tap "+ New Lead" to create one or import existing contacts.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.homeTextColor3,
                      fontSize: 12.5,
                      height: 1.4,
                    ),
                  ),
                  if (controller.hasFilters) ...[
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.redTextColor,
                        side: BorderSide(
                          color: AppColors.redTextColor.withValues(alpha: 0.4),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: controller.resetFilters,
                      icon: const Icon(Icons.filter_alt_off_rounded, size: 16),
                      label: const Text(
                        'Reset All Filters',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        sliver: SliverList.builder(
          itemCount: controller.leads.length,
          itemBuilder: (context, index) =>
              _LeadCard(lead: controller.leads[index], controller: controller),
        ),
      ),
    ];
  }
}

// ---------------------------------------------------------------------------
// Atmospheric Background Painter
// ---------------------------------------------------------------------------

class _LeadAmbientGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Subtle cyber grid
    final gridPaint = Paint()
      ..color = const Color(0xFF1E293B).withValues(alpha: 0.22)
      ..strokeWidth = 0.5;

    const step = 42.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Top-Right Glowing Teal Orb
    final tealGlow = Paint()
      ..shader =
          RadialGradient(
            colors: [
              const Color(0xFF2DD4BF).withValues(alpha: 0.08),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(center: Offset(size.width * 0.9, 80), radius: 180),
          );
    canvas.drawCircle(Offset(size.width * 0.9, 80), 180, tealGlow);

    // Mid-Left Glowing Violet Orb
    final violetGlow = Paint()
      ..shader =
          RadialGradient(
            colors: [
              const Color(0xFFA78BFA).withValues(alpha: 0.06),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * 0.1, size.height * 0.35),
              radius: 170,
            ),
          );
    canvas.drawCircle(
      Offset(size.width * 0.1, size.height * 0.35),
      170,
      violetGlow,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// Header: Stat Cards (Tap to Filter)
// ---------------------------------------------------------------------------

class _StatCards extends StatelessWidget {
  const _StatCards({required this.controller});

  final LeadAdminController controller;

  @override
  Widget build(BuildContext context) {
    final stats = controller.stats.value;
    final cards = <(String, String, Color, IconData)>[
      ('', 'Total Leads', const Color(0xFF818CF8), Icons.groups_rounded),
      ('new', 'New Leads', const Color(0xFF38BDF8), Icons.bolt_rounded),
      (
        'contacted',
        'Contacted',
        const Color(0xFFFBBF24),
        Icons.chat_bubble_outline_rounded,
      ),
      (
        'converted',
        'Converted',
        const Color(0xFF34D399),
        Icons.check_circle_outline_rounded,
      ),
      (
        'cancelled',
        'Cancelled',
        const Color(0xFFFB7185),
        Icons.cancel_outlined,
      ),
    ];

    return SizedBox(
      height: 84,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
        children: [
          for (final (value, label, accentColor, icon) in cards)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Obx(() {
                final isSelected = controller.status.value == value;
                return InkWell(
                  onTap: () => controller.setStatus(value),
                  borderRadius: BorderRadius.circular(14),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 110,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? accentColor.withValues(alpha: 0.16)
                          : const Color(0xFF101725),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected
                            ? accentColor
                            : const Color(0xFF1E293B),
                        width: isSelected ? 1.8 : 1,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: accentColor.withValues(alpha: 0.22),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ]
                          : null,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: isSelected
                                    ? accentColor
                                    : AppColors.homeTextColor3,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.2,
                              ),
                            ),
                            Icon(
                              icon,
                              size: 13,
                              color: isSelected
                                  ? accentColor
                                  : AppColors.homeTextColor3,
                            ),
                          ],
                        ),
                        Text(
                          '${stats.countFor(value.isEmpty ? null : value)}',
                          style: TextStyle(
                            color: isSelected
                                ? accentColor
                                : AppColors.homeTextColor1,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Smart Today Momentum Ribbon
// ---------------------------------------------------------------------------

class _TodayStrip extends StatelessWidget {
  const _TodayStrip({required this.controller});

  final LeadAdminController controller;

  @override
  Widget build(BuildContext context) {
    final stats = controller.stats.value;
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 8, 14, 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF101725),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.accentViolet.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  Icons.radar_rounded,
                  size: 14,
                  color: AppColors.accentViolet,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'TODAY',
                style: TextStyle(
                  color: AppColors.homeTextColor1,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          _PulseMetric(
            label: 'Collected',
            value: '+${stats.todayCreated}',
            color: const Color(0xFF34D399),
          ),
          _PulseMetric(
            label: 'Contacted',
            value: '${stats.todayContacted}',
            color: const Color(0xFF38BDF8),
          ),
          InkWell(
            onTap: () => controller.setFollowup('today'),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: stats.scheduledToday > 0
                    ? AppColors.redTextColor.withValues(alpha: 0.14)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: stats.scheduledToday > 0
                      ? AppColors.redTextColor.withValues(alpha: 0.5)
                      : Colors.transparent,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.alarm_rounded,
                    size: 14,
                    color: stats.scheduledToday > 0
                        ? AppColors.redTextColor
                        : AppColors.homeTextColor3,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Calls due today: ${stats.scheduledToday}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: stats.scheduledToday > 0
                          ? AppColors.redTextColor
                          : AppColors.homeTextColor3,
                      decoration: stats.scheduledToday > 0
                          ? TextDecoration.underline
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PulseMetric extends StatelessWidget {
  const _PulseMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label: ',
          style: TextStyle(color: AppColors.homeTextColor3, fontSize: 12),
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w800,
            fontSize: 12.5,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Search Bar
// ---------------------------------------------------------------------------

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller});

  final LeadAdminController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
      child: TextField(
        controller: controller.searchController,
        style: TextStyle(color: AppColors.homeTextColor1, fontSize: 13.5),
        decoration: InputDecoration(
          hintText: 'Search leads by name, phone, link, or note…',
          hintStyle: TextStyle(
            color: AppColors.homeTextColor3.withValues(alpha: 0.7),
            fontSize: 13,
          ),
          isDense: true,
          filled: true,
          fillColor: const Color(0xFF101725),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: AppColors.primaryColor,
            size: 20,
          ),
          suffixIcon: controller.searchQuery.value.isEmpty
              ? null
              : IconButton(
                  onPressed: controller.clearSearch,
                  icon: Icon(
                    Icons.close_rounded,
                    color: AppColors.homeTextColor3,
                    size: 18,
                  ),
                ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF1E293B)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF1E293B)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: AppColors.primaryColor, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Filter Row
// ---------------------------------------------------------------------------

class _FilterRow extends StatelessWidget {
  const _FilterRow({required this.controller});

  final LeadAdminController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    String labelOf(List<(String, String)> list, String value, String all) =>
        list.firstWhereOrNull((e) => e.$1 == value)?.$2 ?? all;

    final tagOptions = [for (final t in c.tags) ('${t.id}', t.name)];
    final roleOptions = [for (final r in LeadOptions.roles) (r.value, r.label)];
    final followOptions = [
      for (final f in LeadOptions.followups) (f.value, f.label),
      ...LeadOptions.scheduleFilters,
    ];
    final hasDate = c.dateFrom.value.isNotEmpty || c.dateTo.value.isNotEmpty;

    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        children: [
          _CyberFilterChip(
            label: labelOf(tagOptions, c.productTagId.value, 'All Tags'),
            active: c.productTagId.value.isNotEmpty,
            icon: Icons.sell_outlined,
            onTap: () async {
              final v = await pickLeadOption(
                context,
                title: 'Product Tag',
                current: c.productTagId.value,
                options: tagOptions,
                allLabel: 'All Tags',
              );
              if (v != null) c.setProductTag(v);
            },
          ),
          _CyberFilterChip(
            label: labelOf(roleOptions, c.role.value, 'All Roles'),
            active: c.role.value.isNotEmpty,
            icon: Icons.badge_outlined,
            onTap: () async {
              final v = await pickLeadOption(
                context,
                title: 'Role',
                current: c.role.value,
                options: roleOptions,
                allLabel: 'All Roles',
              );
              if (v != null) c.setRole(v);
            },
          ),
          _CyberFilterChip(
            label: labelOf(followOptions, c.followup.value, 'All Follow-ups'),
            active: c.followup.value.isNotEmpty,
            icon: Icons.flag_outlined,
            onTap: () async {
              final v = await pickLeadOption(
                context,
                title: 'Follow-up Tag',
                current: c.followup.value,
                options: followOptions,
                allLabel: 'All Follow-ups',
              );
              if (v != null) c.setFollowup(v);
            },
          ),
          _CyberFilterChip(
            label: labelOf(LeadOptions.sources, c.source.value, 'All Sources'),
            active: c.source.value.isNotEmpty,
            icon: Icons.source_outlined,
            onTap: () async {
              final v = await pickLeadOption(
                context,
                title: 'Source',
                current: c.source.value,
                options: LeadOptions.sources,
                allLabel: 'All Sources',
              );
              if (v != null) c.setSource(v);
            },
          ),
          _CyberFilterChip(
            label: hasDate ? _dateText(c) : 'Date Range',
            icon: Icons.calendar_month_rounded,
            active: hasDate,
            onTap: () => _showDateSheet(context, c),
          ),
          if (c.hasFilters)
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.redTextColor,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                onPressed: c.resetFilters,
                icon: const Icon(Icons.close_rounded, size: 14),
                label: const Text(
                  'Reset Filters',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _dateText(LeadAdminController c) {
    if (c.dateLabel.value.isNotEmpty) return c.dateLabel.value;
    final f = c.dateFrom.value, t = c.dateTo.value;
    if (f.isNotEmpty && t.isNotEmpty) return f == t ? f : '$f – $t';
    return f.isNotEmpty ? 'From $f' : 'Until $t';
  }
}

class _CyberFilterChip extends StatelessWidget {
  const _CyberFilterChip({
    required this.label,
    required this.active,
    required this.onTap,
    required this.icon,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.primaryColor : AppColors.homeTextColor2;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: active
            ? AppColors.primaryColor.withValues(alpha: 0.14)
            : const Color(0xFF101725),
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: active
                    ? AppColors.primaryColor
                    : const Color(0xFF1E293B),
                width: active ? 1.4 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 14, color: color),
                const SizedBox(width: 5),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 140),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.arrow_drop_down_rounded, size: 16, color: color),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _showDateSheet(BuildContext context, LeadAdminController c) {
  final today = dhakaToday();
  final firstOfMonth = DateTime(today.year, today.month);
  final presets = <(String, DateTime, DateTime)>[
    ('Today', today, today),
    (
      'Yesterday',
      today.subtract(const Duration(days: 1)),
      today.subtract(const Duration(days: 1)),
    ),
    ('Last 7 Days', today.subtract(const Duration(days: 6)), today),
    ('This Month', firstOfMonth, today),
    (
      'Last Month',
      DateTime(today.year, today.month - 1),
      firstOfMonth.subtract(const Duration(days: 1)),
    ),
  ];
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFF101725),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      side: BorderSide(color: Color(0xFF1E293B), width: 1),
    ),
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LeadSheetTitle(
              title: 'Filter Date (Bangladesh Time)',
              trailing: c.dateFrom.value.isNotEmpty || c.dateTo.value.isNotEmpty
                  ? TextButton(
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        c.setDateRange('', '');
                      },
                      child: Text(
                        'Clear',
                        style: TextStyle(color: AppColors.redTextColor),
                      ),
                    )
                  : null,
            ),
            for (final (label, from, to) in presets)
              ListTile(
                dense: true,
                title: Text(
                  label,
                  style: TextStyle(
                    color: c.dateLabel.value == label
                        ? AppColors.primaryColor
                        : AppColors.homeTextColor1,
                    fontWeight: c.dateLabel.value == label
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
                subtitle: Text(
                  from == to
                      ? dateParam(from)
                      : '${dateParam(from)} – ${dateParam(to)}',
                  style: TextStyle(
                    color: AppColors.homeTextColor3,
                    fontSize: 11.5,
                  ),
                ),
                trailing: c.dateLabel.value == label
                    ? Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.primaryColor,
                        size: 20,
                      )
                    : null,
                onTap: () {
                  Navigator.pop(sheetContext);
                  c.setDateRange(dateParam(from), dateParam(to), label: label);
                },
              ),
            ListTile(
              dense: true,
              leading: Icon(
                Icons.date_range_rounded,
                color: AppColors.primaryColor,
              ),
              title: Text(
                'Custom Date Range…',
                style: TextStyle(
                  color: AppColors.homeTextColor1,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onTap: () async {
                final range = await showDateRangePicker(
                  context: sheetContext,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(today.year + 1),
                  initialDateRange: DateTimeRange(start: today, end: today),
                );
                if (range != null && sheetContext.mounted) {
                  Navigator.pop(sheetContext);
                  c.setDateRange(dateParam(range.start), dateParam(range.end));
                }
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Result Counter & Items Per Page Row
// ---------------------------------------------------------------------------

class _CountRow extends StatelessWidget {
  const _CountRow({required this.controller});

  final LeadAdminController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final text = c.isLoading.value && c.leads.isEmpty
        ? 'Loading leads…'
        : c.total.value == 0
        ? '0 leads found'
        : 'Showing ${c.from.value}–${c.to.value} of ${c.total.value} leads';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 14, 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: AppColors.homeTextColor3,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (c.isLoading.value && c.leads.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.primaryColor,
                  ),
                ),
              ),
            ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFF101725),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF1E293B)),
            ),
            child: DropdownButton<int>(
              value: c.perPage.value,
              dropdownColor: const Color(0xFF101725),
              underline: const SizedBox.shrink(),
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 16,
                color: AppColors.homeTextColor2,
              ),
              style: TextStyle(
                color: AppColors.homeTextColor2,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
              items: [
                for (final n in LeadAdminController.perPageOptions)
                  DropdownMenuItem(value: n, child: Text('$n / page')),
              ],
              onChanged: (v) {
                if (v != null) c.changePerPage(v);
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Elevated Lead Card
// ---------------------------------------------------------------------------

class _LeadCard extends StatelessWidget {
  const _LeadCard({required this.lead, required this.controller});

  final LeadAdminModel lead;
  final LeadAdminController controller;

  @override
  Widget build(BuildContext context) {
    final role = LeadOptions.find(LeadOptions.roles, lead.role);
    final status = LeadOptions.find(LeadOptions.statuses, lead.status);
    final followup = LeadOptions.find(LeadOptions.followups, lead.followupTag);
    final tag = lead.productTagName.isNotEmpty
        ? lead.productTagName
        : controller.tagName(lead.productTagId);
    final link = pageLinkUri(lead.pageLink);
    final overdue = lead.isOverdue;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF101725),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: overdue
              ? AppColors.redTextColor.withValues(alpha: 0.6)
              : lead.role == 'supplier'
              ? const Color(0xFFC084FC).withValues(alpha: 0.35)
              : const Color(0xFF1E293B),
          width: overdue ? 1.6 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Section: Avatar, Name/Phone, Status Pill
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Role Avatar Squircle
                _RoleAvatar(role: role, isSupplier: lead.role == 'supplier'),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (lead.name.isNotEmpty)
                        Text(
                          lead.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.homeTextColor1,
                            fontWeight: FontWeight.w800,
                            fontSize: 14.5,
                            letterSpacing: -0.2,
                          ),
                        ),
                      Row(
                        children: [
                          Text(
                            lead.phone,
                            style: TextStyle(
                              color: AppColors.primaryColor,
                              fontFamily: 'monospace',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 6),
                          InkWell(
                            onTap: () =>
                                controller.copyText(lead.phone, 'Phone number'),
                            borderRadius: BorderRadius.circular(4),
                            child: Padding(
                              padding: const EdgeInsets.all(2),
                              child: Icon(
                                Icons.copy_rounded,
                                size: 14,
                                color: AppColors.homeTextColor3,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (lead.user != null)
                        Container(
                          margin: const EdgeInsets.only(top: 3),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accentViolet.withValues(
                              alpha: 0.12,
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Dropshipper #${lead.userId ?? lead.user!.id}'
                            '${lead.user!.banned ? ' · Inactive' : ''}',
                            style: TextStyle(
                              color: lead.user!.banned
                                  ? AppColors.redTextColor
                                  : AppColors.accentViolet,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                // Status Pill (Interactive: Tap to change status)
                if (status != null)
                  LeadPill.option(status, onTap: () => _changeStatus(context)),
              ],
            ),
            const SizedBox(height: 12),

            // Quick Actions & Tags Ribbon
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                LeadContactButtons(
                  onCall: () => controller.makePhoneCall(lead.phone, lead),
                  onWhatsApp: () => showWaTemplateSendSheet(
                    context,
                    targetType: 'lead',
                    targetId: lead.id,
                    phone: lead.phoneNormalized.isNotEmpty
                        ? lead.phoneNormalized
                        : lead.phone,
                    name: lead.name,
                    audiences: ['lead', lead.role],
                    onSent: () => controller.refreshLead(lead.id),
                  ),
                ),
                if (followup != null)
                  LeadPill.option(
                    followup,
                    dense: true,
                    onTap: () => showLeadNoteSheet(context, controller, lead),
                  )
                else
                  LeadEmptyPill(
                    label: 'Tag',
                    onTap: () => showLeadNoteSheet(context, controller, lead),
                  ),
                if (tag != null && tag.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF090D13),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF1E293B)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.sell_outlined,
                          size: 11,
                          color: AppColors.homeTextColor3,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          tag,
                          style: TextStyle(
                            color: AppColors.homeTextColor2,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            // Link Section
            if (link != null) ...[
              const SizedBox(height: 10),
              InkWell(
                onTap: () => launchLeadUri(link),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF090D13),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF1E293B)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.open_in_new_rounded,
                        size: 14,
                        color: AppColors.accentBlue,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          lead.pageLink.replaceFirst(
                            RegExp(r'^https?://', caseSensitive: false),
                            '',
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.accentBlue,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 10),

            // Note & Next Call Card
            InkWell(
              onTap: () => showLeadNoteSheet(context, controller, lead),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF090D13),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF1E293B)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.sticky_note_2_outlined,
                          size: 15,
                          color: AppColors.homeTextColor3,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            lead.note.isEmpty
                                ? 'Tap to add conversation notes…'
                                : lead.note,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: lead.note.isEmpty
                                  ? AppColors.homeTextColor3
                                  : AppColors.homeTextColor2,
                              fontSize: 12,
                              fontStyle: lead.note.isEmpty
                                  ? FontStyle.italic
                                  : FontStyle.normal,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (lead.nextCallAt != null) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            overdue
                                ? Icons.alarm_rounded
                                : Icons.event_available_rounded,
                            size: 14,
                            color: overdue
                                ? AppColors.redTextColor
                                : AppColors.accentViolet,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Call Schedule: ${leadDateTime(lead.nextCallAt)}'
                            '${overdue ? ' (Overdue)' : ''}',
                            style: TextStyle(
                              color: overdue
                                  ? AppColors.redTextColor
                                  : AppColors.accentViolet,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Bottom Actions Strip
            Obx(() {
              final busy = controller.busyLeadId.value == lead.id;
              return Row(
                children: [
                  if (lead.user != null && lead.user!.banned)
                    TextButton.icon(
                      onPressed: busy ? null : () => _activate(context),
                      icon: const Icon(Icons.verified_user_rounded, size: 15),
                      label: const Text(
                        'Activate Account',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.greenTextColor,
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  const Spacer(),
                  if (busy)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.primaryColor,
                          ),
                        ),
                      ),
                    ),
                  IconButton(
                    tooltip: 'Notes & Follow-up',
                    onPressed: () =>
                        showLeadNoteSheet(context, controller, lead),
                    icon: Icon(
                      Icons.edit_note_rounded,
                      color: AppColors.accentViolet,
                      size: 22,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit Details',
                    onPressed: () =>
                        showLeadFormSheet(context, controller, lead: lead),
                    icon: Icon(
                      Icons.edit_outlined,
                      size: 19,
                      color: AppColors.homeTextColor2,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Delete Lead',
                    onPressed: busy ? null : () => _delete(context),
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      size: 19,
                      color: AppColors.redTextColor,
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Future<void> _changeStatus(BuildContext context) async {
    final value = await pickLeadOption(
      context,
      title: 'Update Lead Status',
      current: lead.status,
      options: [for (final s in LeadOptions.statuses) (s.value, s.label)],
      includeAll: false,
    );
    if (value == null || value.isEmpty || value == lead.status) return;
    final error = await controller.updateLead(lead.id, {'status': value});
    showLeadSnack(
      error ??
          'Status changed to: ${LeadOptions.find(LeadOptions.statuses, value)?.label ?? value}',
      error: error != null,
    );
  }

  Future<void> _delete(BuildContext context) async {
    final ok = await _confirm(
      context,
      'Delete Lead?',
      'Are you sure you want to permanently delete lead ${lead.displayName}? This cannot be undone.',
      'Delete',
      AppColors.redTextColor,
    );
    if (ok != true) return;
    final error = await controller.deleteLead(lead);
    showLeadSnack(error ?? 'Lead deleted successfully', error: error != null);
  }

  Future<void> _activate(BuildContext context) async {
    final ok = await _confirm(
      context,
      'Activate Dropshipper Account?',
      'Activate the account of '
          '${lead.user?.name.isNotEmpty == true ? lead.user!.name : lead.phone}? '
          'The user will be immediately able to sign in and place orders.',
      'Activate',
      AppColors.greenTextColor,
    );
    if (ok != true) return;
    final error = await controller.activateAccount(lead);
    if (error != null) return showLeadSnack(error, error: true);
    final user = lead.user;
    await showWelcomeMessage(
      userId: lead.userId ?? user!.id,
      name: user?.name.isNotEmpty == true ? user!.name : lead.name,
      phone: lead.phoneNormalized.isNotEmpty
          ? lead.phoneNormalized
          : lead.phone,
      justActivated: true,
    );
  }
}

class _RoleAvatar extends StatelessWidget {
  const _RoleAvatar({required this.role, required this.isSupplier});

  final LeadOption? role;
  final bool isSupplier;

  @override
  Widget build(BuildContext context) {
    final color = isSupplier
        ? const Color(0xFFC084FC)
        : const Color(0xFF818CF8);
    final label = isSupplier ? 'S' : 'D';

    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w900,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}

Future<bool?> _confirm(
  BuildContext context,
  String title,
  String message,
  String action,
  Color color,
) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: const Color(0xFF101725),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFF1E293B)),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: AppColors.homeTextColor1,
          fontWeight: FontWeight.w800,
          fontSize: 16,
        ),
      ),
      content: Text(
        message,
        style: TextStyle(
          color: AppColors.homeTextColor2,
          fontSize: 13,
          height: 1.4,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(
            'Cancel',
            style: TextStyle(
              color: AppColors.homeTextColor3,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: color,
            foregroundColor: AppColors.textColorBlack,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(
            action,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// Pagination Bar
// ---------------------------------------------------------------------------

class _Pagination extends StatelessWidget {
  const _Pagination({required this.controller});

  final LeadAdminController controller;

  @override
  Widget build(BuildContext context) {
    final page = controller.currentPage.value;
    final last = controller.lastPage.value;
    if (last <= 1) return const SizedBox(height: 8);
    final busy = controller.isLoading.value;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: page > 1
                  ? AppColors.primaryColor
                  : AppColors.homeTextColor3,
              side: BorderSide(
                color: page > 1
                    ? AppColors.primaryColor.withValues(alpha: 0.5)
                    : const Color(0xFF1E293B),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: !busy && page > 1
                ? () => controller.changePage(page - 1)
                : null,
            icon: const Icon(Icons.chevron_left_rounded, size: 18),
            label: const Text(
              'Previous',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF101725),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF1E293B)),
              ),
              child: Text(
                'Page $page of $last',
                style: TextStyle(
                  color: AppColors.homeTextColor1,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: page < last
                  ? AppColors.primaryColor
                  : AppColors.homeTextColor3,
              side: BorderSide(
                color: page < last
                    ? AppColors.primaryColor.withValues(alpha: 0.5)
                    : const Color(0xFF1E293B),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: !busy && page < last
                ? () => controller.changePage(page + 1)
                : null,
            icon: const Icon(Icons.chevron_right_rounded, size: 18),
            label: const Text(
              'Next',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
