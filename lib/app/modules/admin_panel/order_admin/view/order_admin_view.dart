import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../common/Color.dart';
import '../../../../routes/app_pages.dart';
import '../controller/order_admin_controller.dart';
import '../model/order_admin_model.dart';
import '../model/order_filter_option_model.dart';

class OrderAdminView extends GetView<OrderAdminController> {
  const OrderAdminView({super.key});

  static const paymentStages = <String>[
    'all',
    'not_delivered',
    'carrybee_pending',
    'dropshipper_pending',
    'supplier_pending',
    'completed',
    'returning',
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final cancelled = controller.cancelledView.value;

      return PopScope(
        canPop: !cancelled,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && cancelled) controller.openCancelledView(false);
        },
        child: Scaffold(
          backgroundColor: AppColors.backgroundColor,
          body: Stack(
            children: [
              // 1. Ambient Cyber Grid Canvas
              Positioned.fill(
                child: CustomPaint(painter: _DarkAmbientGridPainter()),
              ),

              // 2. Top-Right Glowing Radial Orb (Teal)
              Positioned(
                top: -80,
                right: -80,
                child: IgnorePointer(
                  child: Container(
                    width: 260,
                    height: 260,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.primaryColor.withValues(alpha: 0.12),
                          AppColors.primaryColor.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // 3. Center-Left Glowing Radial Orb (Violet)
              Positioned(
                top: 260,
                left: -90,
                child: IgnorePointer(
                  child: Container(
                    width: 260,
                    height: 260,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.accentViolet.withValues(alpha: 0.08),
                          AppColors.accentViolet.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // 4. Main Body Content
              SafeArea(
                child: Column(
                  children: [
                    // Header & Mode Switcher
                    _Header(controller: controller),

                    // Search Field with Glow Border
                    _SearchField(controller: controller),

                    // Filter Actions Ribbon (Supplier, Dropshipper, Date, Stage)
                    _FilterRow(controller: controller),

                    // Active Filters Removable Chips
                    if (controller.activeFilters.isNotEmpty)
                      _ActiveFilters(controller: controller),

                    // Multi-Status Filter Carousel (when not in cancelled view)
                    if (!cancelled) _StatusFilters(controller: controller),

                    // Inline Error Notice (if orders already present)
                    if (controller.errorMessage.value != null &&
                        controller.orders.isNotEmpty)
                      _InlineError(message: controller.errorMessage.value!),

                    // Linear Loading Progress
                    if (controller.isLoading.value &&
                        controller.orders.isNotEmpty)
                      LinearProgressIndicator(
                        minHeight: 2,
                        color: AppColors.primaryColor,
                        backgroundColor: Colors.transparent,
                      ),

                    // Orders List View / State Content
                    Expanded(child: _orderContent(context)),

                    // Bottom Pagination Bar
                    _PaginationBar(controller: controller),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _orderContent(BuildContext context) {
    if (controller.isLoading.value && controller.orders.isEmpty) {
      return const _LoadingOrders();
    }
    if (controller.errorMessage.value != null && controller.orders.isEmpty) {
      return _OrdersError(
        message: controller.errorMessage.value!,
        onRetry: controller.loadOrders,
      );
    }
    if (controller.orders.isEmpty) {
      return RefreshIndicator(
        onRefresh: controller.refreshAll,
        color: AppColors.primaryColor,
        backgroundColor: AppColors.secondbackgroundColor,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          children: [
            const SizedBox(height: 90),
            Center(
              child: Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF101725),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.07),
                  ),
                ),
                child: Icon(
                  Icons.inbox_outlined,
                  size: 38,
                  color: AppColors.homeTextColor3,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                controller.hasFilters
                    ? 'No orders match these active filters.'.tr
                    : 'No orders found in this workspace.'.tr,
                style: TextStyle(
                  color: AppColors.homeTextColor2,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Center(
              child: Text(
                'Try adjusting your search query, status or date range.'.tr,
                style: TextStyle(color: AppColors.homeTextColor3, fontSize: 12),
              ),
            ),
            if (controller.hasFilters) ...[
              const SizedBox(height: 16),
              Center(
                child: FilledButton.icon(
                  onPressed: controller.clearAllFilters,
                  icon: const Icon(Icons.clear_all_rounded, size: 16),
                  label: Text('Reset Filters'.tr),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    foregroundColor: AppColors.textColorBlack,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: controller.refreshAll,
      color: AppColors.primaryColor,
      backgroundColor: AppColors.secondbackgroundColor,
      child: ListView.builder(
        controller: controller.scrollController,
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 16),
        itemCount: controller.orders.length,
        itemBuilder: (context, index) {
          final order = controller.orders[index];
          return _OrderCard(
            order: order,
            controller: controller,
            onTap: () => _openDetails(order),
          );
        },
      ),
    );
  }
}

void _openDetails(OrderAdminModel order) {
  Get.toNamed(Routes.ORDER_DETAILS_ADMIN, arguments: order.id);
}

// ---------------------------------------------------------------------------
// 1. Header & Live System Status
// ---------------------------------------------------------------------------

class _Header extends StatelessWidget {
  const _Header({required this.controller});

  final OrderAdminController controller;

  @override
  Widget build(BuildContext context) {
    final cancelled = controller.cancelledView.value;
    final primaryColor = cancelled
        ? AppColors.redTextColor
        : AppColors.primaryColor;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
      child: Row(
        children: [
          if (cancelled) ...[
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => controller.openCancelledView(false),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFF101725),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white,
                    size: 19,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: primaryColor,
                        boxShadow: [
                          BoxShadow(
                            color: primaryColor.withValues(alpha: 0.6),
                            blurRadius: 5,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      controller.title.tr,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                        color: Colors.white,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  controller.isLoading.value && controller.orders.isEmpty
                      ? 'Synchronizing orders…'.tr
                      : controller.countLabel,
                  style: TextStyle(
                    color: AppColors.homeTextColor3,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          // Cancelled Orders Toggle Chip
          if (!cancelled)
            InkWell(
              onTap: () => controller.openCancelledView(true),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.redTextColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.redTextColor.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.cancel_outlined,
                      size: 13,
                      color: AppColors.redTextColor,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Cancelled'.tr,
                      style: TextStyle(
                        color: AppColors.redTextColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(width: 8),
          // Refresh Button
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: controller.refreshAll,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFF101725),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.07),
                  ),
                ),
                child: Icon(
                  Icons.refresh_rounded,
                  size: 18,
                  color: AppColors.homeTextColor2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2. Smart Search Field
// ---------------------------------------------------------------------------

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller});

  final OrderAdminController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 8),
      child: Obx(() {
        final isFocused = controller.isSearchFocused.value;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: const Color(0xFF101725),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isFocused
                  ? AppColors.primaryColor.withValues(alpha: 0.6)
                  : Colors.white.withValues(alpha: 0.07),
              width: isFocused ? 1.4 : 1,
            ),
            boxShadow: isFocused
                ? [
                    BoxShadow(
                      color: AppColors.primaryColor.withValues(alpha: 0.15),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: TextField(
            controller: controller.searchController,
            focusNode: controller.searchFocusNode,
            textInputAction: TextInputAction.search,
            style: const TextStyle(color: Colors.white, fontSize: 13.5),
            decoration: InputDecoration(
              hintText: 'Order #, customer, dropshipper or shop…'.tr,
              hintStyle: TextStyle(
                color: AppColors.homeTextColor3,
                fontSize: 12.5,
              ),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: isFocused
                    ? AppColors.primaryColor
                    : AppColors.homeTextColor3,
                size: 20,
              ),
              suffixIcon: controller.searchQuery.value.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search'.tr,
                      onPressed: controller.clearSearch,
                      icon: Icon(
                        Icons.close_rounded,
                        color: AppColors.homeTextColor2,
                        size: 18,
                      ),
                    ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                vertical: 11,
                horizontal: 12,
              ),
              isDense: true,
            ),
          ),
        );
      }),
    );
  }
}

// ---------------------------------------------------------------------------
// 3. Filter Action Ribbon
// ---------------------------------------------------------------------------

class _FilterRow extends StatelessWidget {
  const _FilterRow({required this.controller});

  final OrderAdminController controller;

  @override
  Widget build(BuildContext context) {
    final vendor = controller.vendor.value;
    final dropshipper = controller.dropshipper.value;
    final hasDate =
        controller.dateFrom.value.isNotEmpty ||
        controller.dateTo.value.isNotEmpty;
    final stage = controller.paymentStage.value;

    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        children: [
          _FilterChipButton(
            icon: Icons.store_mall_directory_rounded,
            label: vendor?.title ?? 'Supplier'.tr,
            active: vendor != null,
            color: AppColors.accentViolet,
            onTap: () => _showVendorPicker(context, controller),
          ),
          _FilterChipButton(
            icon: Icons.person_search_rounded,
            label: dropshipper?.title ?? 'Dropshipper'.tr,
            active: dropshipper != null,
            color: AppColors.greenTextColor,
            onTap: () => _showDropshipperPicker(context, controller),
          ),
          _FilterChipButton(
            icon: Icons.calendar_month_rounded,
            label: hasDate ? controller.dateDescription() : 'Date'.tr,
            active: hasDate,
            color: AppColors.golden,
            onTap: () => _showDateSheet(context, controller),
          ),
          if (!controller.cancelledView.value)
            _FilterChipButton(
              icon: Icons.payments_rounded,
              label: stage == 'all'
                  ? 'Payment stage'.tr
                  : paymentStageLabel(stage).tr,
              active: stage != 'all',
              color: AppColors.accentBlue,
              onTap: () => _showPaymentStageSheet(context, controller),
            ),
        ],
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(
              color: active
                  ? color.withValues(alpha: 0.16)
                  : const Color(0xFF101725),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: active
                    ? color.withValues(alpha: 0.5)
                    : Colors.white.withValues(alpha: 0.06),
                width: active ? 1.2 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 14,
                  color: active ? color : AppColors.homeTextColor3,
                ),
                const SizedBox(width: 6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 130),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: active ? Colors.white : AppColors.homeTextColor2,
                      fontSize: 11.5,
                      fontWeight: active ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 3),
                Icon(
                  Icons.arrow_drop_down_rounded,
                  size: 16,
                  color: active ? color : AppColors.homeTextColor3,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 4. Multi-Status Filter Carousel
// ---------------------------------------------------------------------------

class _StatusFilters extends StatelessWidget {
  const _StatusFilters({required this.controller});

  final OrderAdminController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      margin: const EdgeInsets.only(top: 6),
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        children: [
          _StatusChip(
            label: 'All Orders'.tr,
            count: controller.allStatusCount,
            color: AppColors.primaryColor,
            selected: controller.selectedStatusId.value == null,
            onTap: () => controller.selectStatus(null),
          ),
          for (final status in controller.statuses)
            _StatusChip(
              label: status.name,
              count: status.ordersCount,
              color: _statusColor(status.name),
              selected: controller.selectedStatusId.value == status.id,
              trailingIcon: status.id == OrderAdminController.cancelledStatusId
                  ? Icons.open_in_new_rounded
                  : null,
              onTap: () => controller.selectStatus(status.id),
            ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.count,
    required this.color,
    required this.selected,
    required this.onTap,
    this.trailingIcon,
  });

  final String label;
  final int count;
  final Color color;
  final bool selected;
  final VoidCallback onTap;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              gradient: selected
                  ? LinearGradient(
                      colors: [
                        color.withValues(alpha: 0.22),
                        color.withValues(alpha: 0.08),
                      ],
                    )
                  : null,
              color: selected ? null : const Color(0xFF101725),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected
                    ? color.withValues(alpha: 0.6)
                    : Colors.white.withValues(alpha: 0.06),
                width: selected ? 1.3 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selected) ...[
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color,
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.8),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 7),
                ],
                Text(
                  label,
                  style: TextStyle(
                    color: selected ? Colors.white : AppColors.homeTextColor2,
                    fontSize: 11.5,
                    fontWeight: selected ? FontWeight.bold : FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? color.withValues(alpha: 0.25)
                        : const Color(0xFF162030),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      color: selected ? color : AppColors.homeTextColor3,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (trailingIcon != null) ...[
                  const SizedBox(width: 4),
                  Icon(trailingIcon, size: 12, color: color),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 5. Active Filters Strip
// ---------------------------------------------------------------------------

class _ActiveFilters extends StatelessWidget {
  const _ActiveFilters({required this.controller});

  final OrderAdminController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      margin: const EdgeInsets.only(top: 4),
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        children: [
          for (final filter in controller.activeFilters)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Container(
                padding: const EdgeInsets.only(left: 8, right: 3),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.primaryColor.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      filter.$2,
                      style: TextStyle(
                        color: AppColors.primaryColor,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    InkWell(
                      onTap: () => controller.clearFilter(filter.$1),
                      borderRadius: BorderRadius.circular(4),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(
                          Icons.close_rounded,
                          size: 13,
                          color: AppColors.primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          TextButton(
            onPressed: controller.clearAllFilters,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              visualDensity: VisualDensity.compact,
            ),
            child: Text(
              'Clear all'.tr,
              style: TextStyle(
                color: AppColors.redTextColor,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 6. Elevated Order Card Component
// ---------------------------------------------------------------------------

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.controller,
    required this.onTap,
  });

  final OrderAdminModel order;
  final OrderAdminController controller;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(order.status.name);
    final orderDisplayNumber = order.orderNumber.isNotEmpty
        ? order.orderNumber
        : '#${order.id}';

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF101725),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: statusColor.withValues(alpha: 0.28),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: statusColor.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Order Number & Status Badge
                Row(
                  children: [
                    InkWell(
                      onTap: () => controller.copyText(
                        orderDisplayNumber,
                        'Order Number'.tr,
                      ),
                      borderRadius: BorderRadius.circular(6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            orderDisplayNumber,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Icon(
                            Icons.copy_rounded,
                            size: 13,
                            color: AppColors.homeTextColor3,
                          ),
                        ],
                      ),
                    ),
                    if (order.hasConsignment) ...[
                      const SizedBox(width: 6),
                      Tooltip(
                        message: 'Consignment created'.tr,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: AppColors.golden.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(
                            Icons.lock_rounded,
                            size: 12,
                            color: AppColors.golden,
                          ),
                        ),
                      ),
                    ],
                    const Spacer(),
                    _Badge(
                      label: order.status.name.isEmpty
                          ? 'Processing'.tr
                          : order.status.name,
                      color: statusColor,
                    ),
                  ],
                ),

                const SizedBox(height: 4),

                // Order Placed Date
                Row(
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 12,
                      color: AppColors.homeTextColor3,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _dateTime(order.createdAt),
                      style: TextStyle(
                        color: AppColors.homeTextColor3,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),
                Divider(height: 1, color: Colors.white.withValues(alpha: 0.05)),
                const SizedBox(height: 10),

                // Customer Contact Line
                _ContactLine(
                  icon: Icons.person_rounded,
                  iconColor: AppColors.accentBlue,
                  name: order.customerName.isEmpty
                      ? 'Customer'.tr
                      : order.customerName,
                  phone: order.customerPhone,
                  controller: controller,
                ),

                // Dropshipper Line (if present)
                if (order.user != null) ...[
                  const SizedBox(height: 6),
                  _DropshipperLine(user: order.user!, controller: controller),
                ],

                const SizedBox(height: 10),

                // Ordered Items Preview Strip
                _ItemsPreview(items: order.items),

                const SizedBox(height: 10),

                // Financials & Advance Strip
                Row(
                  children: [
                    Expanded(child: _AdvanceBadge(advance: order.advance)),
                    const SizedBox(width: 8),
                    Text(
                      _money(order.total),
                      style: TextStyle(
                        color: AppColors.primaryColor,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // 3-Step Payment Settlement Pipeline
                _PaymentProgress(
                  progress: order.paymentProgress,
                  onAuditRequested: () =>
                      _showAmounts(context, order.paymentProgress),
                ),

                // Courier Issue Warning Banner (if present)
                if (order.hasCourierIssue) ...[
                  const SizedBox(height: 8),
                  _CourierIssue(reason: order.courierIssueReason),
                ],

                const SizedBox(height: 8),
                Divider(height: 1, color: Colors.white.withValues(alpha: 0.05)),
                const SizedBox(height: 6),

                // Card Footer Actions: Supplier Name & Status Change Button
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.storefront_rounded,
                            size: 13,
                            color: AppColors.homeTextColor3,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              order.vendor?.shopName.isNotEmpty == true
                                  ? order.vendor!.shopName
                                  : 'Supplier · Direct'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.homeTextColor3,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Obx(() {
                      final busy = controller.updatingOrderId.value == order.id;
                      return FilledButton.icon(
                        onPressed: busy
                            ? null
                            : () =>
                                  _showStatusSheet(context, controller, order),
                        icon: busy
                            ? const SizedBox(
                                width: 12,
                                height: 12,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.swap_horiz_rounded, size: 14),
                        label: Text(
                          'Update'.tr,
                          style: const TextStyle(fontSize: 11.5),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF172338),
                          foregroundColor: AppColors.primaryColor,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(
                              color: AppColors.primaryColor.withValues(
                                alpha: 0.3,
                              ),
                            ),
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                      );
                    }),
                    const SizedBox(width: 6),
                    // Navigate to details button
                    InkWell(
                      onTap: onTap,
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF141D2B),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 12,
                          color: Colors.white,
                        ),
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
}

class _ContactLine extends StatelessWidget {
  const _ContactLine({
    required this.icon,
    required this.iconColor,
    required this.name,
    required this.phone,
    required this.controller,
    this.trailing,
  });

  final IconData icon;
  final Color iconColor;
  final String name;
  final String phone;
  final OrderAdminController controller;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15, color: iconColor),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
        if (trailing != null) ...[trailing!, const SizedBox(width: 4)],
        if (phone.isNotEmpty) ...[
          InkWell(
            onTap: () => controller.copyText(phone, 'Phone Number'.tr),
            borderRadius: BorderRadius.circular(4),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Text(
                phone,
                style: TextStyle(fontSize: 11.5, color: AppColors.accentBlue),
              ),
            ),
          ),
          const SizedBox(width: 4),
          _ActionIcon(
            tooltip: 'Call'.tr,
            icon: CupertinoIcons.phone_fill,
            color: AppColors.primaryColor,
            onTap: () => controller.makePhoneCall(phone),
          ),
          _ActionIcon(
            tooltip: 'WhatsApp'.tr,
            icon: Icons.chat_bubble_rounded,
            color: AppColors.greenTextColor,
            onTap: () => controller.openWhatsApp(phone),
          ),
        ],
      ],
    );
  }
}

class _ActionIcon extends StatelessWidget {
  const _ActionIcon({
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, size: 13, color: color),
          ),
        ),
      ),
    );
  }
}

class _DropshipperLine extends StatelessWidget {
  const _DropshipperLine({required this.user, required this.controller});

  final OrderUserAdminModel user;
  final OrderAdminController controller;

  @override
  Widget build(BuildContext context) {
    final count = user.completedOrderCount;
    final color = count == null
        ? AppColors.homeTextColor3
        : count > 5
        ? AppColors.greenTextColor
        : AppColors.golden;

    return _ContactLine(
      icon: Icons.local_shipping_rounded,
      iconColor: AppColors.greenTextColor,
      name: user.name.isEmpty ? 'Dropshipper #${user.id}' : user.name,
      phone: user.phone,
      controller: controller,
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Text(
          count == null ? '? done' : '$count done',
          style: TextStyle(
            color: color,
            fontSize: 9.5,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _ItemsPreview extends StatelessWidget {
  const _ItemsPreview({required this.items});

  final List<OrderItemAdminModel> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Text(
        'No item details available'.tr,
        style: TextStyle(color: AppColors.homeTextColor3, fontSize: 11),
      );
    }
    final shown = items.take(2).toList();

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF0C131D),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < shown.length; i++) ...[
            if (i > 0) const SizedBox(height: 7),
            Row(
              children: [
                _ItemThumbnail(url: shown[i].imageUrl),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        shown[i].productName.isEmpty
                            ? 'Product'.tr
                            : shown[i].productName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      if (shown[i].shopName.isNotEmpty)
                        Text(
                          shown[i].shopName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.homeTextColor3,
                            fontSize: 10.5,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF172030),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '×${shown[i].quantity}',
                    style: TextStyle(
                      color: AppColors.homeTextColor2,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (items.length > 2) ...[
            const SizedBox(height: 6),
            Text(
              '+${items.length - 2} ${'more items…'.tr}',
              style: TextStyle(
                fontSize: 10.5,
                color: AppColors.accentBlue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ItemThumbnail extends StatelessWidget {
  const _ItemThumbnail({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    Widget placeholder() => Container(
      color: const Color(0xFF141D2B),
      child: Icon(
        Icons.image_outlined,
        size: 16,
        color: AppColors.homeTextColor3,
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 38,
        height: 38,
        child: url.isEmpty
            ? placeholder()
            : Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => placeholder(),
              ),
      ),
    );
  }
}

class _AdvanceBadge extends StatelessWidget {
  const _AdvanceBadge({required this.advance});

  final OrderAdvanceAdminModel advance;

  @override
  Widget build(BuildContext context) {
    final status = advance.displayStatus;
    final color = switch (status) {
      'Advance approved' => AppColors.greenTextColor,
      'Pending verification' => AppColors.golden,
      'Rejected' => AppColors.redTextColor,
      'Released / refunded' => AppColors.accentBlue,
      _ => AppColors.homeTextColor3,
    };
    final label = status == 'Advance approved'
        ? [
            'Advance ${_money(advance.amount)}',
            if (advance.method.isNotEmpty) advance.method,
          ].join(' · ')
        : status;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 7. Payment Pipeline Progress (Dark Cyber Tone Native)
// ---------------------------------------------------------------------------

class _Tone {
  const _Tone(this.fill, this.text, this.border);

  final Color fill;
  final Color text;
  final Color border;

  static const green = _Tone(
    Color(0xFF0F261F),
    Color(0xFF34D399),
    Color(0xFF059669),
  );
  static const amber = _Tone(
    Color(0xFF261D0F),
    Color(0xFFFBBF24),
    Color(0xFFD97706),
  );
  static const grey = _Tone(
    Color(0xFF131B2A),
    Color(0xFF94A3B8),
    Color(0xFF263244),
  );
  static const red = _Tone(
    Color(0xFF2A141A),
    Color(0xFFFB7185),
    Color(0xFFE11D48),
  );
}

class _PaymentProgress extends StatelessWidget {
  const _PaymentProgress({
    required this.progress,
    required this.onAuditRequested,
  });

  final OrderPaymentProgressAdminModel progress;
  final VoidCallback onAuditRequested;

  @override
  Widget build(BuildContext context) {
    final tone = switch (progress.stage) {
      'completed' => _Tone.green,
      'cancelled' => _Tone.red,
      'returning' || 'not_delivered' || '' => _Tone.grey,
      _ => _Tone.amber,
    };
    final carrybee = progress.carrybee;
    final supplier = progress.supplier;
    final showSteps = progress.stage != 'cancelled';

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onAuditRequested,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFF0C131D),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.04)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.account_balance_wallet_rounded,
                  size: 13,
                  color: AppColors.homeTextColor3,
                ),
                const SizedBox(width: 5),
                Text(
                  'Settlement Pipeline'.tr,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: AppColors.homeTextColor3,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                _TonePill(label: progress.label, tone: tone, bold: true),
              ],
            ),
            if (showSteps) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 5,
                runSpacing: 5,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _PaymentStep(
                    label: 'CarryBee',
                    step: carrybee,
                    notApplicableLabel: 'No courier'.tr,
                    onTap: onAuditRequested,
                  ),
                  const _Arrow(),
                  _PaymentStep(
                    label: 'Dropshipper',
                    step: progress.dropshipper,
                    onTap: onAuditRequested,
                  ),
                  const _Arrow(),
                  _PaymentStep(
                    label: 'Supplier',
                    step: supplier,
                    onTap: onAuditRequested,
                  ),
                ],
              ),
              if (carrybee.applicable && carrybee.paid)
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Text(
                    [
                      if ((carrybee.invoiceId ?? '').isNotEmpty)
                        carrybee.invoiceId!,
                      if ((carrybee.paidTo ?? '').isNotEmpty)
                        'Paid to ${carrybee.paidTo} account'
                      else
                        'Paid',
                    ].join(' · '),
                    style: TextStyle(
                      fontSize: 10.5,
                      color: AppColors.greenTextColor,
                    ),
                  ),
                ),
              if (supplier.applicable &&
                  !supplier.paid &&
                  supplier.direction == 'we_receive')
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: _TonePill(
                    label: 'Receivable from supplier'.tr,
                    tone: _Tone.amber,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow();

  @override
  Widget build(BuildContext context) => Icon(
    Icons.arrow_forward_ios_rounded,
    size: 9,
    color: AppColors.homeTextColor3,
  );
}

class _TonePill extends StatelessWidget {
  const _TonePill({required this.label, required this.tone, this.bold = false});

  final String label;
  final _Tone tone;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: tone.fill,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: tone.border),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: tone.text,
          fontSize: 10,
          fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
        ),
      ),
    );
  }
}

class _PaymentStep extends StatelessWidget {
  const _PaymentStep({
    required this.label,
    required this.step,
    required this.onTap,
    this.notApplicableLabel,
  });

  final String label;
  final PaymentStepAdminModel step;
  final VoidCallback onTap;
  final String? notApplicableLabel;

  @override
  Widget build(BuildContext context) {
    final Widget chip;
    if (!step.applicable) {
      chip = Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: _Tone.grey.fill,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _Tone.grey.border),
        ),
        child: Text(
          notApplicableLabel ?? '– $label',
          style: TextStyle(
            color: _Tone.grey.text,
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    } else {
      chip = _TonePill(
        label: '${step.paid ? '✓' : '○'} $label',
        tone: step.paid ? _Tone.green : _Tone.grey,
      );
    }
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: chip,
    );
  }
}

// ---------------------------------------------------------------------------
// 8. Amount Audit Modal Sheet
// ---------------------------------------------------------------------------

void _showAmounts(BuildContext context, OrderPaymentProgressAdminModel p) {
  final lines = <String>[];
  final cb = p.carrybee;
  if (!cb.applicable) {
    lines.add('CarryBee: no courier payment');
  } else if (cb.paid) {
    lines.add(
      [
        'CarryBee paid',
        if ((cb.invoiceId ?? '').isNotEmpty) cb.invoiceId!,
        if ((cb.paidTo ?? '').isNotEmpty) 'to ${cb.paidTo} account',
        if (cb.paidAt.isNotEmpty) _dateTime(cb.paidAt),
      ].join(' · '),
    );
  } else {
    lines.add('CarryBee payment pending');
  }
  final ds = p.dropshipper;
  if (!ds.applicable) {
    lines.add('Dropshipper: not applicable');
  } else {
    lines.add(
      'Dropshipper profit ${_money(ds.amount)} '
      '${ds.paid ? 'paid' : 'pending'}'
      '${ds.paid && ds.paidAt.isNotEmpty ? ' · ${_dateTime(ds.paidAt)}' : ''}',
    );
  }
  final sp = p.supplier;
  if (!sp.applicable) {
    lines.add('Supplier: not applicable');
  } else {
    final base = sp.direction == 'we_receive'
        ? 'We will get ${_money(sp.amount)} from the supplier'
        : 'We pay ${_money(sp.amount)} to the supplier';
    lines.add(
      sp.paid
          ? '$base · settled${sp.paidAt.isNotEmpty ? ' · ${_dateTime(sp.paidAt)}' : ''}'
          : base,
    );
  }
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.secondbackgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SheetTitle(title: 'Settlement Audit'.tr),
            const SizedBox(height: 8),
            for (final line in lines)
              Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF101725),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle_outline_rounded,
                      size: 16,
                      color: AppColors.primaryColor,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        line,
                        style: TextStyle(
                          color: AppColors.homeTextColor1,
                          fontSize: 12.5,
                        ),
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

// ---------------------------------------------------------------------------
// 9. Status Change Sheet & Dialog
// ---------------------------------------------------------------------------

Future<void> _showStatusSheet(
  BuildContext context,
  OrderAdminController controller,
  OrderAdminModel order,
) async {
  final statusId = await showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.secondbackgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(sheetContext).size.height * .7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _SheetTitle(
              title:
                  'Change Status · ${order.orderNumber.isEmpty ? '#${order.id}' : order.orderNumber}',
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                children: [
                  for (final status in controller.statuses)
                    ListTile(
                      dense: true,
                      enabled: status.id != order.status.id,
                      title: Text(
                        status.name,
                        style: TextStyle(
                          color: status.id == order.status.id
                              ? AppColors.homeTextColor3
                              : Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle:
                          status.id == OrderAdminController.completedStatusId
                          ? Text(
                              'Opens order details for the completion checklist'
                                  .tr,
                              style: TextStyle(
                                color: AppColors.homeTextColor3,
                                fontSize: 11,
                              ),
                            )
                          : null,
                      trailing: status.id == order.status.id
                          ? Text(
                              'Current'.tr,
                              style: TextStyle(
                                color: AppColors.primaryColor,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          : null,
                      onTap: () => Navigator.pop(sheetContext, status.id),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
  if (statusId == null || !context.mounted) return;
  if (statusId == OrderAdminController.completedStatusId) {
    _openDetails(order);
    return;
  }

  var result = await controller.changeStatus(order, statusId);
  if (!context.mounted) return;
  if (result.needsOverride) {
    final reason = await _askOverrideReason(
      context,
      controller,
      result.message,
    );
    if (reason == null || !context.mounted) return;
    result = await controller.changeStatus(
      order,
      statusId,
      overrideReason: reason,
    );
    if (!context.mounted) return;
  }
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      backgroundColor: const Color(0xFF142030),
      content: Text(
        result.message.isEmpty
            ? (result.success
                  ? 'Status updated successfully'.tr
                  : 'Status change failed'.tr)
            : result.message,
        style: const TextStyle(color: Colors.white),
      ),
    ),
  );
}

Future<String?> _askOverrideReason(
  BuildContext context,
  OrderAdminController controller,
  String message,
) {
  controller.overrideReasonController.clear();
  return showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.surfaceColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text(
        'Override required'.tr,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (message.isNotEmpty)
            Text(
              message,
              style: TextStyle(color: AppColors.homeTextColor2, fontSize: 13),
            ),
          const SizedBox(height: 12),
          TextField(
            controller: controller.overrideReasonController,
            autofocus: true,
            maxLength: 500,
            maxLines: 3,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: 'Reason for override'.tr,
              labelStyle: TextStyle(color: AppColors.homeTextColor3),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(
            'Cancel'.tr,
            style: TextStyle(color: AppColors.homeTextColor3),
          ),
        ),
        FilledButton(
          onPressed: () {
            final reason = controller.overrideReasonController.text.trim();
            if (reason.isNotEmpty) Navigator.pop(dialogContext, reason);
          },
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primaryColor,
            foregroundColor: AppColors.textColorBlack,
          ),
          child: Text('Override'.tr),
        ),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// 10. Supporting Pickers, Sheets & Small Widgets
// ---------------------------------------------------------------------------

Future<void> _showVendorPicker(
  BuildContext context,
  OrderAdminController controller,
) {
  controller.loadVendors();
  final query = ''.obs;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.secondbackgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => _PickerSheet(
      title: 'Filter by Supplier'.tr,
      hint: 'Shop name, contact person or ID…'.tr,
      onQuery: (value) => query.value = value.trim().toLowerCase(),
      selectedId: controller.vendor.value?.id,
      onClear: controller.vendor.value == null
          ? null
          : () {
              Navigator.pop(sheetContext);
              controller.selectVendor(null);
            },
      body: Obx(() {
        if (controller.vendorsLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.vendorsError.value != null) {
          return _SheetMessage(
            message: controller.vendorsError.value!,
            onRetry: () => controller.loadVendors(force: true),
          );
        }
        final q = query.value;
        final options = q.isEmpty
            ? controller.vendorOptions.toList()
            : controller.vendorOptions
                  .where((option) => option.searchText.contains(q))
                  .toList();
        return _OptionList(
          options: options,
          selectedId: controller.vendor.value?.id,
          onSelect: (option) {
            Navigator.pop(sheetContext);
            controller.selectVendor(option);
          },
        );
      }),
    ),
  );
}

Future<void> _showDropshipperPicker(
  BuildContext context,
  OrderAdminController controller,
) {
  controller.searchDropshippers('', immediate: true);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.secondbackgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => _PickerSheet(
      title: 'Filter by Dropshipper'.tr,
      hint: 'Name, phone number or email…'.tr,
      onQuery: controller.searchDropshippers,
      selectedId: controller.dropshipper.value?.id,
      onClear: controller.dropshipper.value == null
          ? null
          : () {
              Navigator.pop(sheetContext);
              controller.selectDropshipper(null);
            },
      body: Obx(() {
        if (controller.dropshippersLoading.value &&
            controller.dropshipperOptions.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.dropshippersError.value != null) {
          return _SheetMessage(
            message: controller.dropshippersError.value!,
            onRetry: () => controller.searchDropshippers('', immediate: true),
          );
        }
        return _OptionList(
          options: controller.dropshipperOptions.toList(),
          selectedId: controller.dropshipper.value?.id,
          onSelect: (option) {
            Navigator.pop(sheetContext);
            controller.selectDropshipper(option);
          },
        );
      }),
    ),
  );
}

class _PickerSheet extends StatelessWidget {
  const _PickerSheet({
    required this.title,
    required this.hint,
    required this.onQuery,
    required this.body,
    this.selectedId,
    this.onClear,
  });

  final String title;
  final String hint;
  final ValueChanged<String> onQuery;
  final Widget body;
  final int? selectedId;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height * .75;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SizedBox(
        height: height,
        child: Column(
          children: [
            _SheetTitle(title: title, onClear: onClear),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF101725),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
                child: TextField(
                  autofocus: true,
                  onChanged: onQuery,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: TextStyle(
                      color: AppColors.homeTextColor3,
                      fontSize: 13,
                    ),
                    isDense: true,
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: AppColors.primaryColor,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 11,
                      horizontal: 10,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

class _SheetTitle extends StatelessWidget {
  const _SheetTitle({required this.title, this.onClear});

  final String title;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ),
          if (onClear != null)
            TextButton(
              onPressed: onClear,
              child: Text(
                'Clear'.tr,
                style: TextStyle(color: AppColors.redTextColor),
              ),
            ),
        ],
      ),
    );
  }
}

class _OptionList extends StatelessWidget {
  const _OptionList({
    required this.options,
    required this.selectedId,
    required this.onSelect,
  });

  final List<OrderFilterOptionModel> options;
  final int? selectedId;
  final ValueChanged<OrderFilterOptionModel> onSelect;

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) {
      return _SheetMessage(message: 'No matches found.'.tr);
    }
    return ListView.builder(
      itemCount: options.length,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      itemBuilder: (context, index) {
        final option = options[index];
        final selected = option.id == selectedId;
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 3),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primaryColor.withValues(alpha: 0.12)
                : const Color(0xFF101725),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected
                  ? AppColors.primaryColor.withValues(alpha: 0.4)
                  : Colors.white.withValues(alpha: 0.04),
            ),
          ),
          child: ListTile(
            dense: true,
            title: Text(
              option.title,
              style: TextStyle(
                color: selected ? Colors.white : AppColors.homeTextColor1,
                fontWeight: selected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
            subtitle: option.subtitle.isEmpty
                ? null
                : Text(
                    option.subtitle,
                    style: TextStyle(
                      color: AppColors.homeTextColor3,
                      fontSize: 11,
                    ),
                  ),
            trailing: selected
                ? Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.primaryColor,
                    size: 18,
                  )
                : null,
            onTap: () => onSelect(option),
          ),
        );
      },
    );
  }
}

class _SheetMessage extends StatelessWidget {
  const _SheetMessage({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.homeTextColor2),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 10),
              FilledButton(
                onPressed: onRetry,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: AppColors.textColorBlack,
                ),
                child: Text('Retry'.tr),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Future<void> _showDateSheet(
  BuildContext context,
  OrderAdminController controller,
) {
  final today = _dhakaToday();
  void apply(BuildContext sheetContext, DateTime from, DateTime to, String l) {
    Navigator.pop(sheetContext);
    controller.setDateRange(_dateParam(from), _dateParam(to), label: l);
  }

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.secondbackgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) {
      final firstOfMonth = DateTime(today.year, today.month);
      final presets = <(String, DateTime, DateTime)>[
        ('Today', today, today),
        (
          'Yesterday',
          today.subtract(const Duration(days: 1)),
          today.subtract(const Duration(days: 1)),
        ),
        ('Last 7 days', today.subtract(const Duration(days: 6)), today),
        ('This month', firstOfMonth, today),
        (
          'Last month',
          DateTime(today.year, today.month - 1),
          firstOfMonth.subtract(const Duration(days: 1)),
        ),
      ];
      final hasDate =
          controller.dateFrom.value.isNotEmpty ||
          controller.dateTo.value.isNotEmpty;

      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SheetTitle(
                title: 'Order Date (Bangladesh Time)'.tr,
                onClear: hasDate
                    ? () {
                        Navigator.pop(sheetContext);
                        controller.setDateRange('', '');
                      }
                    : null,
              ),
              for (final preset in presets)
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 3),
                  decoration: BoxDecoration(
                    color: controller.datePresetLabel.value == preset.$1
                        ? AppColors.golden.withValues(alpha: 0.12)
                        : const Color(0xFF101725),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: controller.datePresetLabel.value == preset.$1
                          ? AppColors.golden.withValues(alpha: 0.4)
                          : Colors.white.withValues(alpha: 0.04),
                    ),
                  ),
                  child: ListTile(
                    dense: true,
                    title: Text(
                      preset.$1.tr,
                      style: TextStyle(
                        color: controller.datePresetLabel.value == preset.$1
                            ? Colors.white
                            : AppColors.homeTextColor1,
                        fontWeight:
                            controller.datePresetLabel.value == preset.$1
                            ? FontWeight.bold
                            : FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      preset.$2 == preset.$3
                          ? _dateParam(preset.$2)
                          : '${_dateParam(preset.$2)} – ${_dateParam(preset.$3)}',
                      style: TextStyle(
                        color: AppColors.homeTextColor3,
                        fontSize: 11,
                      ),
                    ),
                    trailing: controller.datePresetLabel.value == preset.$1
                        ? Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.golden,
                            size: 18,
                          )
                        : null,
                    onTap: () =>
                        apply(sheetContext, preset.$2, preset.$3, preset.$1),
                  ),
                ),
              Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF101725),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.primaryColor.withValues(alpha: 0.3),
                  ),
                ),
                child: ListTile(
                  dense: true,
                  leading: Icon(
                    Icons.date_range_rounded,
                    color: AppColors.primaryColor,
                    size: 18,
                  ),
                  title: Text(
                    'Custom range…'.tr,
                    style: TextStyle(
                      color: AppColors.primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onTap: () async {
                    final initialStart =
                        DateTime.tryParse(controller.dateFrom.value) ?? today;
                    final initialEnd =
                        DateTime.tryParse(controller.dateTo.value) ??
                        initialStart;
                    final range = await showDateRangePicker(
                      context: sheetContext,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(today.year + 1),
                      initialDateRange: DateTimeRange(
                        start: initialStart.isAfter(initialEnd)
                            ? initialEnd
                            : initialStart,
                        end: initialEnd.isBefore(initialStart)
                            ? initialStart
                            : initialEnd,
                      ),
                      helpText: 'Filter orders by date'.tr,
                    );
                    if (range != null && sheetContext.mounted) {
                      apply(sheetContext, range.start, range.end, '');
                    }
                  },
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
    },
  );
}

Future<void> _showPaymentStageSheet(
  BuildContext context,
  OrderAdminController controller,
) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.secondbackgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _SheetTitle(title: 'Payment Stage Pipeline'.tr),
            for (final stage in OrderAdminView.paymentStages)
              Container(
                margin: const EdgeInsets.symmetric(vertical: 3),
                decoration: BoxDecoration(
                  color: controller.paymentStage.value == stage
                      ? AppColors.accentBlue.withValues(alpha: 0.12)
                      : const Color(0xFF101725),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: controller.paymentStage.value == stage
                        ? AppColors.accentBlue.withValues(alpha: 0.4)
                        : Colors.white.withValues(alpha: 0.04),
                  ),
                ),
                child: ListTile(
                  dense: true,
                  title: Text(
                    paymentStageLabel(stage).tr,
                    style: TextStyle(
                      color: controller.paymentStage.value == stage
                          ? Colors.white
                          : AppColors.homeTextColor1,
                      fontWeight: controller.paymentStage.value == stage
                          ? FontWeight.bold
                          : FontWeight.w500,
                    ),
                  ),
                  trailing: controller.paymentStage.value == stage
                      ? Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.accentBlue,
                          size: 18,
                        )
                      : null,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    controller.selectPaymentStage(stage);
                  },
                ),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// 11. Courier Issue Banner & Badges
// ---------------------------------------------------------------------------

class _CourierIssue extends StatelessWidget {
  const _CourierIssue({required this.reason});

  final String reason;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.golden.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.golden.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.report_gmailerrorred_rounded,
            size: 15,
            color: AppColors.golden,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              reason,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.golden,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: .35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 10.5,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 12. Bottom Pagination Bar
// ---------------------------------------------------------------------------

class _PaginationBar extends StatelessWidget {
  const _PaginationBar({required this.controller});

  final OrderAdminController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final page = controller.currentPage.value;
      final last = controller.lastPage.value;
      final busy = controller.isLoading.value;

      return Container(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
        decoration: BoxDecoration(
          color: const Color(0xFF0C131D),
          border: Border(
            top: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
          ),
        ),
        child: Row(
          children: [
            // Previous Page Button
            IconButton(
              tooltip: 'Previous page'.tr,
              onPressed: !busy && page > 1
                  ? () => controller.changePage(page - 1)
                  : null,
              icon: Icon(
                Icons.chevron_left_rounded,
                color: page > 1 ? Colors.white : AppColors.homeTextColor3,
              ),
            ),
            // Page Indicator
            Text(
              'Page $page of $last',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            // Next Page Button
            IconButton(
              tooltip: 'Next page'.tr,
              onPressed: !busy && page < last
                  ? () => controller.changePage(page + 1)
                  : null,
              icon: Icon(
                Icons.chevron_right_rounded,
                color: page < last ? Colors.white : AppColors.homeTextColor3,
              ),
            ),
            const Spacer(),
            // Per page dropdown
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF141D2B),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
              ),
              child: DropdownButton<int>(
                value: controller.perPage.value,
                dropdownColor: const Color(0xFF141D2B),
                underline: const SizedBox.shrink(),
                icon: Icon(
                  Icons.arrow_drop_down_rounded,
                  color: AppColors.homeTextColor2,
                ),
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
                items: const [20, 50, 100]
                    .map(
                      (value) => DropdownMenuItem(
                        value: value,
                        child: Text('$value / page'),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) controller.changePerPage(value);
                },
              ),
            ),
          ],
        ),
      );
    });
  }
}

// ---------------------------------------------------------------------------
// 13. Inline Error, Loading & Error States
// ---------------------------------------------------------------------------

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(14, 2, 14, 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.redTextColor.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.redTextColor.withValues(alpha: 0.3),
        ),
      ),
      child: Text(
        message,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: AppColors.redTextColor,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _LoadingOrders extends StatelessWidget {
  const _LoadingOrders();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF131D2E),
      highlightColor: const Color(0xFF1F2C42),
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 16),
        itemCount: 5,
        itemBuilder: (_, __) => Container(
          height: 195,
          margin: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }
}

class _OrdersError extends StatelessWidget {
  const _OrdersError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF101725),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.redTextColor.withValues(alpha: 0.35),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.redTextColor.withValues(alpha: 0.15),
                ),
                child: Icon(
                  Icons.cloud_off_rounded,
                  size: 26,
                  color: AppColors.redTextColor,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Unable to Load Orders'.tr,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.homeTextColor3, fontSize: 12),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: Text('Retry'.tr),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: AppColors.textColorBlack,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 14. Ambient Grid Painter
// ---------------------------------------------------------------------------

class _DarkAmbientGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.015)
      ..strokeWidth = 1.0;

    const step = 40.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// 15. Helper Formatters
// ---------------------------------------------------------------------------

Color _statusColor(String status) {
  final value = status.toLowerCase();
  if (value.contains('cancel') || value.contains('lost')) {
    return AppColors.redTextColor;
  }
  if (value.contains('return')) {
    return AppColors.accentCoral;
  }
  if (value.contains('deliver') || value.contains('complete')) {
    return AppColors.greenTextColor;
  }
  if (value.contains('ship') || value.contains('transit')) {
    return AppColors.accentViolet;
  }
  if (value.contains('confirm') || value.contains('accept')) {
    return AppColors.primaryColor;
  }
  if (value.contains('pending')) {
    return AppColors.golden;
  }
  return AppColors.accentBlue;
}

String _money(num value) {
  final negative = value < 0;
  final fixed = value.abs().toStringAsFixed(2);
  final parts = fixed.split('.');
  var whole = parts[0];
  if (whole.length > 3) {
    final last3 = whole.substring(whole.length - 3);
    var rest = whole.substring(0, whole.length - 3);
    final groups = <String>[];
    while (rest.length > 2) {
      groups.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) groups.insert(0, rest);
    whole = '${groups.join(',')},$last3';
  }
  return '${negative ? '-' : ''}৳$whole.${parts[1]}';
}

const _months = [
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

String _dateTime(String value) {
  final parsed = DateTime.tryParse(value);
  if (parsed == null) return value.isEmpty ? '—' : value;
  final utc = parsed.isUtc
      ? parsed
      : DateTime.utc(
          parsed.year,
          parsed.month,
          parsed.day,
          parsed.hour,
          parsed.minute,
          parsed.second,
        );
  final d = utc.add(const Duration(hours: 6));
  final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final period = d.hour >= 12 ? 'PM' : 'AM';
  return '${d.day} ${_months[d.month - 1]} ${d.year} · $hour:${d.minute.toString().padLeft(2, '0')} $period';
}

DateTime _dhakaToday() {
  final d = DateTime.now().toUtc().add(const Duration(hours: 6));
  return DateTime(d.year, d.month, d.day);
}

String _dateParam(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
