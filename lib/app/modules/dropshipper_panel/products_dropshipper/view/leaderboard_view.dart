import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/bangla.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../common/page_contents.dart';
import '../controller/leaderboard_controller.dart';
import '../model/leaderboard_row.dart';
import 'widgets/product_parts.dart';

/// Best selling products of a period, with places gained or lost.
class LeaderboardView extends GetView<LeaderboardController> {
  const LeaderboardView({super.key});

  Future<void> _pickDates(BuildContext context) async {
    final now = DateTime.now();
    final range = controller.range.value;
    final start = DateTime.tryParse(range['start_date'] ?? '');
    final end = DateTime.tryParse(range['end_date'] ?? '');
    final last = DateTime(now.year, now.month, now.day + 1);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: last,
      initialDateRange: start == null || end == null || end.isAfter(last)
          ? null
          : DateTimeRange(start: start, end: end),
    );
    if (picked != null) controller.chooseDates(picked.start, picked.end);
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: controller.load,
    child: Obx(() {
      final shown = controller.shown;
      return SingleChildScrollView(
        key: const PageStorageKey('leaderboard'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        child: PageContents(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HomeText(
                'Ranked by Total Sales. $_range',
                color: AppColors.homeTextColor3,
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  spacing: 6,
                  children: [
                    for (final MapEntry(:key, :value)
                        in LeaderboardController.periods.entries)
                      ProductChip(
                        value,
                        selected: controller.period.value == key,
                        onTap: () => key == 'custom'
                            ? _pickDates(context)
                            : controller.choosePeriod(key),
                      ),
                  ],
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    HomeText(
                      'Results',
                      color: AppColors.homeTextColor3,
                      size: 12.5,
                    ),
                    const SizedBox(width: 10),
                    for (final limit in LeaderboardController.limits) ...[
                      ProductChip(
                        '$limit',
                        selected: controller.limit.value == limit,
                        onTap: () => controller.chooseLimit(limit),
                      ),
                      const SizedBox(width: 6),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (controller.loading.value)
                const HomeLoadingRows(count: 6, height: 66)
              else if (controller.failed.value)
                ProductMessage(
                  'Unable to load the product leaderboard.',
                  onRetry: controller.load,
                )
              else if (controller.rows.isEmpty)
                const ProductMessage('No product sales found for this period.')
              else ...[
                const _Filters(),
                const SizedBox(height: 10),
                if (shown.isEmpty)
                  ProductMessage(
                    'No products in this list match.',
                    action: 'Clear filters',
                    onRetry: controller.clearFilters,
                  ),
                for (final row in shown) _Row(row),
              ],
            ],
          ),
        ),
      );
    }),
  );

  String get _range {
    String day(String? value) => shortDateTime(value).split(',').first;
    final range = controller.range.value;
    if (range.isEmpty) return 'All Time';
    final (start, end) = (day(range['start_date']), day(range['end_date']));
    return start == end ? start : '$start – $end';
  }
}

class _Filters extends StatefulWidget {
  const _Filters();

  @override
  State<_Filters> createState() => _FiltersState();
}

class _FiltersState extends State<_Filters> {
  final controller = Get.find<LeaderboardController>();
  late final _field = TextEditingController(text: controller.search.value);
  late final Worker _cleared;

  @override
  void initState() {
    super.initState();
    _cleared = ever(controller.search, (text) {
      if (text.isEmpty) _field.clear();
    });
  }

  @override
  void dispose() {
    _cleared.dispose();
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextField(
        controller: _field,
        onChanged: (text) => controller.search.value = text,
        style: authInputStyle,
        decoration: authDecoration(
          hint: 'Search name or SKU',
          icon: Icons.search_rounded,
        ),
      ),
      Obx(
        () => controller.compared
            ? Wrap(
                spacing: 6,
                children: [
                  for (final (view, label) in const [
                    ('all', 'All'),
                    ('rising', 'Rising'),
                    ('new', 'New'),
                  ])
                    ProductChip(
                      '$label ${controller.countOf(view)}',
                      selected: controller.view.value == view,
                      onTap: () => controller.view.value = view,
                    ),
                ],
              )
            : const SizedBox.shrink(),
      ),
    ],
  );
}

class _Row extends GetView<LeaderboardController> {
  const _Row(this.row);

  final LeaderboardRow row;

  static const _medals = {
    1: Color(0xFFFBBF24),
    2: Color(0xFFCBD5E1),
    3: Color(0xFFFDBA74),
  };

  @override
  Widget build(BuildContext context) {
    final product = row.product;
    final medal = _medals[row.rank];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: const Color(0xFF101725),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: medal?.withValues(alpha: 0.6) ?? const Color(0xFF1E293B),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          // A deleted product keeps its place but has no page.
          onTap: product == null
              ? null
              : () => controller.root.open(DropshipperPaths.product(row.id)),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                SizedBox(
                  width: 38,
                  child: Column(
                    children: [
                      Text(
                        '${row.rank}',
                        style: TextStyle(
                          color: medal ?? AppColors.homeTextColor1,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      _movement(),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox.square(
                    dimension: 52,
                    child: ProductPhoto(product?.image, width: 52),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product?.name ?? 'Unavailable product',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.homeTextColor1,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        product?.sku ?? 'ID: ${row.id}',
                        style: TextStyle(
                          color: AppColors.homeTextColor3,
                          fontSize: 11.5,
                        ),
                      ),
                      const SizedBox(height: 5),
                      LinearProgressIndicator(
                        value: row.share,
                        minHeight: 4,
                        borderRadius: BorderRadius.circular(4),
                        color: AppColors.primaryColor,
                        backgroundColor: const Color(0xFF1E293B),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      groupDigits(row.total),
                      style: TextStyle(
                        color: AppColors.homeTextColor1,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Sales',
                      style: TextStyle(
                        color: AppColors.homeTextColor3,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _movement() {
    final moved = row.moved;
    if (moved == null && !row.isNew) return const SizedBox.shrink();
    final (text, color) = row.isNew
        ? ('New', AppColors.accentBlue)
        : moved! > 0
        ? ('▲ $moved', AppColors.greenTextColor)
        : moved < 0
        ? ('▼ ${-moved}', AppColors.redTextColor)
        : ('–', AppColors.homeTextColor3);
    return Text(
      text,
      style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700),
    );
  }
}
