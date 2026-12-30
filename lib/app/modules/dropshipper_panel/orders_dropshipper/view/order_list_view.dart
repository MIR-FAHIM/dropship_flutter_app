import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../checkout_dropshipper/model/order_math.dart' show signedTaka;
import '../../common/bangla.dart';
import '../../common/page_contents.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../products_dropshipper/model/product.dart' show taka;
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/order_list_controller.dart';
import '../model/dropship_order.dart';
import '../model/order_stage.dart';
import 'widgets/order_bits.dart';

class OrderListView extends GetView<OrderListController> {
  const OrderListView({super.key});

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: () => controller.load(quiet: true),
    child: CustomScrollView(
      key: const PageStorageKey('orders'),
      controller: controller.scroll,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: PageContents(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  const _Search(),
                  const _Filters(),
                  const _Sections(),
                  Obx(
                    () => HomeText(
                      controller.loading.value
                          ? 'Loading orders…'
                          : '${groupDigits(controller.total.value)} orders',
                      color: AppColors.homeTextColor3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Obx(_list),
        SliverToBoxAdapter(child: Obx(_end)),
      ],
    ),
  );

  Widget _list() {
    final orders = controller.orders.toList();
    if (controller.loading.value) {
      return const SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: 12),
        sliver: SliverToBoxAdapter(
          child: HomeLoadingRows(count: 4, height: 190),
        ),
      );
    }
    if (orders.isEmpty) {
      return SliverToBoxAdapter(
        child: controller.problem.isNotEmpty
            ? ProductMessage(controller.problem.value, onRetry: controller.load)
            : controller.hasFilter
            ? ProductMessage(
                'No orders match these filters.',
                action: 'Clear filters',
                onRetry: controller.clearFilters,
              )
            : ProductMessage(
                'আপনার এখনো কোনো অর্ডার নেই।',
                action: 'পণ্য দেখুন',
                onRetry: () => controller.root.open(DropshipperPaths.products),
              ),
      );
    }
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      sliver: SliverList.builder(
        itemCount: orders.length,
        itemBuilder: (_, index) =>
            _OrderCard(orders[index], key: ValueKey(orders[index].id)),
      ),
    );
  }

  Widget _end() {
    if (controller.loading.value || controller.orders.isEmpty) {
      return const SizedBox.shrink();
    }
    if (controller.loadingMore.value) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return controller.problem.isEmpty
        ? const SizedBox(height: 10)
        : Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: HomeSmallButton('আরও দেখুন', onTap: controller.loadMore),
            ),
          );
  }
}

class _Search extends GetView<OrderListController> {
  const _Search();

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller.searchField,
    builder: (_, _) => TextField(
      controller: controller.searchField,
      onChanged: controller.typed,
      onSubmitted: controller.submit,
      textInputAction: TextInputAction.search,
      style: authInputStyle,
      decoration: authDecoration(
        hint: 'Name, phone, Order ID, Consignment ID',
        icon: Icons.search_rounded,
        suffix: controller.searchField.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                onPressed: () {
                  controller.searchField.clear();
                  controller.submit('');
                },
                icon: Icon(
                  Icons.close_rounded,
                  color: AppColors.homeTextColor3,
                ),
              ),
      ),
    ),
  );
}

class _ChipRow extends StatelessWidget {
  const _ChipRow(this.chips);

  final List<Widget> chips;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(spacing: 6, children: chips),
  );
}

class _Filters extends GetView<OrderListController> {
  const _Filters();

  @override
  Widget build(BuildContext context) => Obx(() {
    final period = controller.period.value;
    final range = controller.range.value;
    final status = controller.status.value;
    return _ChipRow([
      if (controller.hasFilter)
        ActionChip(
          onPressed: controller.clearFilters,
          visualDensity: VisualDensity.compact,
          backgroundColor: const Color(0xFF2A1620),
          side: const BorderSide(color: Color(0xFF7F1D3A)),
          label: Text(
            '✕ Clear',
            style: TextStyle(
              color: AppColors.redTextColor,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ProductChip(
        '${orderStatuses[status] ?? 'Order Status'} ▾',
        selected: status != 0,
        onTap: () => _pickStatus(context),
      ),
      for (final value in OrderPeriod.values)
        ProductChip(
          value == OrderPeriod.custom && range != null
              ? '${OrderListController.day(range.start)} – '
                    '${OrderListController.day(range.end)}'
              : value.label,
          selected: value == period,
          onTap: () => value == OrderPeriod.custom
              ? _pickRange(context)
              : controller.choosePeriod(value),
        ),
    ]);
  });

  Future<void> _pickStatus(BuildContext context) async {
    final id = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0E1521),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.75,
      ),
      builder: (context) => SafeArea(
        child: Material(
          type: MaterialType.transparency,
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final MapEntry(key: id, value: name) in {
                0: 'All statuses',
                ...orderStatuses,
              }.entries)
                ListTile(
                  dense: true,
                  onTap: () => Navigator.pop(context, id),
                  title: Text(
                    name,
                    style: TextStyle(
                      color: AppColors.homeTextColor1,
                      fontSize: 14.5,
                    ),
                  ),
                  trailing: id == controller.status.value
                      ? Icon(Icons.check_rounded, color: AppColors.primaryColor)
                      : null,
                ),
            ],
          ),
        ),
      ),
    );
    if (id != null) controller.chooseStatus(id);
  }

  Future<void> _pickRange(BuildContext context) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final days = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: today,
      currentDate: today,
      initialDateRange: controller.range.value,
    );
    if (days != null) controller.choosePeriod(OrderPeriod.custom, days);
  }
}

/// Sections with their counts, and the stages of the chosen one.
class _Sections extends GetView<OrderListController> {
  const _Sections();

  @override
  Widget build(BuildContext context) => Obx(() {
    final counts = Map.of(controller.counts);
    final section = controller.section.value;
    final stage = controller.stage.value;
    final chosen = OrderSection.all.firstWhere((s) => s.key == section);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        _ChipRow([
          for (final item in OrderSection.all)
            ProductChip(
              '${item.label} ${counts[item.key] ?? 0}',
              selected: item.key == section,
              onTap: () => controller.chooseSection(item.key),
            ),
        ]),
        if (chosen.stages.isNotEmpty)
          _ChipRow([
            for (final MapEntry(:key, :value) in {
              '': chosen.totalLabel,
              ...chosen.stages,
            }.entries)
              ProductChip(
                '$value ${counts[key.isEmpty ? section : '$section.$key'] ?? 0}',
                selected: key == stage,
                onTap: () => controller.chooseSection(section, key),
              ),
          ]),
      ],
    );
  });
}

class _OrderCard extends GetView<OrderListController> {
  const _OrderCard(this.order, {super.key});

  final DropshipOrder order;

  @override
  Widget build(BuildContext context) => HomeCard(
    padding: EdgeInsets.zero,
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => controller.open(order),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _top(),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: HomeText(
                      order.customer.isEmpty ? '—' : order.customer,
                      color: AppColors.homeTextColor1,
                    ),
                  ),
                  if (order.phone.isNotEmpty) PhoneText(order.phone),
                ],
              ),
              const SizedBox(height: 6),
              _money(),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OrderTag(
                    order.isCollected ? 'COD: Collected' : 'COD: Not collected',
                    color: order.isCollected
                        ? AppColors.greenTextColor
                        : AppColors.homeTextColor3,
                  ),
                  if (order.payout case final payout?)
                    OrderTag(
                      'Profit payout · '
                      '${payout.status == 'paid' ? 'Paid' : 'Unpaid'}',
                      color: payout.status == 'paid'
                          ? AppColors.greenTextColor
                          : AppColors.golden,
                      onTap: () => controller.root.open(
                        DropshipperPaths.payoutInvoice(payout.number),
                      ),
                    ),
                ],
              ),
              if (order.consignment.isNotEmpty) ...[
                const Divider(color: Color(0xFF1E293B)),
                ParcelRow(order),
              ],
            ],
          ),
        ),
      ),
    ),
  );

  Widget _top() => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox.square(
          dimension: 48,
          child: ProductPhoto(order.items.firstOrNull?.image, width: 48),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              order.number,
              style: TextStyle(
                color: AppColors.homeTextColor1,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
            HomeText(
              '${shortDateTime(order.createdAt)}'
              '${order.items.length > 1 ? ' · ${order.items.length} items' : ''}',
              size: 11.5,
              color: AppColors.homeTextColor3,
            ),
            const SizedBox(height: 5),
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OrderTag(
                  order.status.isEmpty ? '—' : order.status,
                  color: orderStatusColor(order.status),
                ),
                if (order.stage.isNotEmpty) HomeText(order.stage, size: 12),
              ],
            ),
          ],
        ),
      ),
      Icon(Icons.chevron_right_rounded, color: AppColors.homeTextColor3),
    ],
  );

  Widget _money() {
    Widget cell(String label, String value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HomeText(label, size: 11, color: AppColors.homeTextColor3),
          HomeText(value, size: 12.5, color: AppColors.homeTextColor1),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF0B111C),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              cell('Total COD', taka(order.cod)),
              cell('Admin ৳', '−${taka(order.cost)}'),
              cell('Delivery', '−${taka(order.deliveryCharge)}'),
              cell('1% COD', '−${taka(order.codFee)}'),
            ],
          ),
          const Divider(color: Color(0xFF1E293B), height: 14),
          Row(
            children: [
              Expanded(
                child: HomeText('Profit', color: AppColors.homeTextColor1),
              ),
              Text(
                signedTaka(order.profit),
                style: TextStyle(
                  color: order.profit < 0
                      ? AppColors.redTextColor
                      : AppColors.greenTextColor,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
