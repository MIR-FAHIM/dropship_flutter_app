import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../lead_admin/view/lead_admin_helpers.dart'
    show dateParam, dhakaToday, showLeadSnack;
import '../../wa_template_admin/view/wa_template_send_sheet.dart';
import '../controller/potential_dropshippers_controller.dart';
import '../model/potential_person.dart';
import '../model/potential_text.dart';
import 'potential_person_card.dart';
import 'potential_sheets.dart';
import 'potential_style.dart';

/// Admin → Potential Dropshippers. Loads again every time it is opened.
class PotentialDropshippersView extends StatefulWidget {
  const PotentialDropshippersView({super.key});

  @override
  State<PotentialDropshippersView> createState() =>
      _PotentialDropshippersViewState();
}

class _PotentialDropshippersViewState extends State<PotentialDropshippersView> {
  final controller = Get.find<PotentialDropshippersController>();

  @override
  void initState() {
    super.initState();
    controller.load();
  }

  Future<void> _save(PotentialPerson p, Map<String, dynamic> changes) async {
    final error = await controller.save(p.id, changes);
    showLeadSnack(error ?? 'Saved', error: error != null);
  }

  Future<void> _chooseFollowUp(PotentialPerson p) async {
    final today = dhakaToday();
    final start = p.followUpOn ?? today;
    final day = await showDatePicker(
      context: context,
      initialDate: start,
      firstDate: start.isBefore(today) ? start : today,
      lastDate: DateTime(today.year + 2),
      helpText: 'Follow up on',
    );
    if (day != null) await _save(p, {'follow_up_on': dateParam(day)});
  }

  Future<void> _whatsApp(PotentialPerson p) => showWaTemplateSendSheet(
    context,
    targetType: 'user',
    targetId: p.id,
    phone: p.phone,
    name: p.name,
    audiences: const ['dropshipper'],
    onSent: () async {
      final error = await controller.markContacted(p);
      if (error != null) showLeadSnack(error, error: true);
    },
  );

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.backgroundColor,
      child: RefreshIndicator(
        onRefresh: controller.load,
        color: AppColors.primaryColor,
        backgroundColor: potentialCardBg,
        child: Obx(() {
          final rows = controller.visible;
          final saving = controller.saving.toSet();
          final rules = controller.rules.value;
          return CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(14),
                sliver: SliverToBoxAdapter(
                  child: _Header(controller: controller),
                ),
              ),
              if (rows.isEmpty)
                SliverToBoxAdapter(child: _Empty(controller: controller))
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  sliver: SliverList.builder(
                    itemCount: rows.length,
                    itemBuilder: (context, i) {
                      final p = rows[i];
                      return PotentialPersonCard(
                        key: ValueKey(p.id),
                        person: p,
                        isSaving: saving.contains(p.id),
                        onCampaign: () =>
                            showCampaignInviteSheet(context, controller, p),
                        onMarketing: () =>
                            showMarketingInviteSheet(context, controller, p),
                        onWhatsApp: () => _whatsApp(p),
                        onStatus: (status) => _save(p, {'status': status}),
                        onFollowUp: () => _chooseFollowUp(p),
                        onClearFollowUp: () => _save(p, {'follow_up_on': null}),
                        onNote: () =>
                            showPotentialNoteSheet(context, controller, p),
                      );
                    },
                  ),
                ),
              if (rules != null)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  sliver: SliverToBoxAdapter(child: _Rules(rules: rules)),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          );
        }),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.controller});

  final PotentialDropshippersController controller;

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.homeTextColor3;
    return Obx(() {
      final open = controller.open;
      final filter = controller.filter.value;
      final hasData = controller.rules.value != null;
      int level(String key) => open.where((p) => p.level == key).length;
      final due = open.where((p) => p.due).length;

      Widget tile(int i) {
        final (key, label, help) = potentialStages[i];
        return Expanded(
          child: _StageTile(
            count: hasData
                ? '${open.where((p) => p.stage == key).length}'
                : '–',
            label: '${i + 1}. $label',
            help: help,
            isSelected: filter.stage == key,
            onTap: () => controller.toggleStage(key),
          ),
        );
      }

      Widget pair(Widget a, Widget b) =>
          Row(children: [a, const SizedBox(width: 8), b]);

      Widget pick(
        String label,
        String all,
        String value,
        Map<String, String> options,
        PotentialFilter Function(String value) change,
      ) => Expanded(
        child: PotentialDropdown(
          label: label,
          value: value,
          options: {'': all, ...options},
          onChanged: (v) => controller.filter.value = change(v),
        ),
      );

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  hasData
                      ? [
                          '${open.length} people',
                          '${level('hot')} hot',
                          '${level('warm')} warm',
                          if (due > 0) '$due to follow up now',
                        ].join(' · ')
                      : 'Dropshippers to bring to a campaign or professional marketing',
                  style: TextStyle(color: AppColors.homeTextColor2, fontSize: 13),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.homeTextColor1,
                  side: const BorderSide(color: Color(0xFF334155)),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                onPressed: () => showAddDropshipperSheet(context, controller),
                icon: const Icon(Icons.person_add_alt_rounded, size: 17),
                label: const Text('Add dropshipper'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          IntrinsicHeight(child: pair(tile(0), tile(1))),
          const SizedBox(height: 8),
          IntrinsicHeight(child: pair(tile(2), tile(3))),
          const SizedBox(height: 12),
          TextField(
            controller: controller.searchController,
            style: TextStyle(color: AppColors.homeTextColor1, fontSize: 14),
            decoration: potentialField(
              'Name, phone or ID',
              prefix: Icon(Icons.search_rounded, color: muted, size: 20),
              suffix: controller.search.value.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear',
                      onPressed: controller.searchController.clear,
                      icon: Icon(Icons.close_rounded, color: muted, size: 18),
                    ),
            ),
          ),
          const SizedBox(height: 8),
          pair(
            pick(
              'Level',
              'All levels',
              filter.level,
              potentialLevels,
              (v) => filter.copyWith(level: v),
            ),
            pick(
              'Status',
              'All open',
              filter.status,
              potentialStatuses,
              (v) => filter.copyWith(status: v),
            ),
          ),
          const SizedBox(height: 8),
          pair(
            pick(
              'Campaign or marketing',
              'Campaign and marketing',
              filter.track,
              potentialTracks,
              (v) => filter.copyWith(track: v),
            ),
            pick(
              'What they did',
              'Everything they did',
              filter.group,
              potentialGroups,
              (v) => filter.copyWith(group: v),
            ),
          ),
          if (controller.isFiltered && controller.people.isNotEmpty)
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${controller.visible.length} found',
                    style: TextStyle(color: muted, fontSize: 13),
                  ),
                ),
                TextButton(
                  onPressed: controller.clearFilters,
                  child: const Text('Clear filters'),
                ),
              ],
            ),
          if (controller.isLoading.value && controller.people.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: LinearProgressIndicator(
                minHeight: 2,
                color: AppColors.primaryColor,
                backgroundColor: potentialBorder,
              ),
            ),
          if (controller.errorMessage.value != null &&
              controller.people.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'Could not refresh: ${controller.errorMessage.value}',
                style: TextStyle(color: AppColors.redTextColor, fontSize: 12.5),
              ),
            ),
        ],
      );
    });
  }
}

class _StageTile extends StatelessWidget {
  const _StageTile({
    required this.count,
    required this.label,
    required this.help,
    required this.isSelected,
    required this.onTap,
  });

  final String count;
  final String label;
  final String help;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected
            ? AppColors.primaryColor.withValues(alpha: 0.12)
            : potentialCardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: isSelected ? AppColors.primaryColor : potentialBorder,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  count,
                  style: TextStyle(
                    color: AppColors.homeTextColor1,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    color: AppColors.homeTextColor1,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  help,
                  style: TextStyle(
                    color: AppColors.homeTextColor3,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.controller});

  final PotentialDropshippersController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final noData = controller.people.isEmpty;
      final error = noData ? controller.errorMessage.value : null;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(
          children: [
            if (noData && controller.isLoading.value)
              CircularProgressIndicator(color: AppColors.primaryColor)
            else ...[
              Icon(
                error != null
                    ? Icons.cloud_off_rounded
                    : Icons.person_search_rounded,
                size: 40,
                color: error != null
                    ? AppColors.redTextColor
                    : AppColors.primaryColor,
              ),
              const SizedBox(height: 12),
              Text(
                error ??
                    (noData
                        ? 'Nobody has enough points right now.'
                        : 'Nobody matches this filter.'),
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.homeTextColor2, fontSize: 14),
              ),
              if (error != null)
                TextButton(
                  onPressed: controller.load,
                  child: const Text('Try again'),
                ),
            ],
          ],
        ),
      );
    });
  }
}

class _Rules extends StatelessWidget {
  const _Rules({required this.rules});

  final PotentialRules rules;

  @override
  Widget build(BuildContext context) {
    final r = rules;
    final style = TextStyle(
      color: AppColors.homeTextColor2,
      fontSize: 12.5,
      height: 1.4,
    );
    return Material(
      color: potentialCardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: potentialBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        shape: const Border(),
        iconColor: AppColors.homeTextColor3,
        collapsedIconColor: AppColors.homeTextColor3,
        title: Text(
          'How the points are counted',
          style: TextStyle(
            color: AppColors.homeTextColor1,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        children: [
          for (final (what, points) in r.points)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: Text(what, style: style)),
                  const SizedBox(width: 12),
                  Flexible(
                    flex: 2,
                    child: Text(
                      points,
                      textAlign: TextAlign.end,
                      style: style.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'Last ${r.days} days. ${r.hot} or more is Hot, ${r.warm} to ${r.hot - 1} is Warm. '
            'Logging in gives no points. People you contacted stay here even when their points go down. '
            '"Not interested" rests for ${r.restDays} days.',
            style: style.copyWith(color: AppColors.homeTextColor3),
          ),
        ],
      ),
    );
  }
}
