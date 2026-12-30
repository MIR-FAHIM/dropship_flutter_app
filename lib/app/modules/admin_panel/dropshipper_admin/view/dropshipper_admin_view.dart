import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../common/Color.dart';
import '../controller/dropshipper_admin_controller.dart';
import '../model/dropshipper_admin_model.dart';
import 'welcome_message_sheet.dart';

class DropshipperAdminView extends GetView<DropshipperAdminController> {
  const DropshipperAdminView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          // Ambient Cyber Grid Canvas
          Positioned.fill(
            child: CustomPaint(painter: _DarkAmbientGridPainter()),
          ),

          // Top-right Glowing Radial Orb (Emerald Green)
          Positioned(
            top: -70,
            right: -70,
            child: IgnorePointer(
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.greenTextColor.withValues(alpha: 0.12),
                      AppColors.greenTextColor.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Bottom-left Glowing Radial Orb (Teal)
          Positioned(
            bottom: -60,
            left: -60,
            child: IgnorePointer(
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primaryColor.withValues(alpha: 0.09),
                      AppColors.primaryColor.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Main Reactive Content
          SafeArea(
            child: Obx(() {
              if (controller.isLoading.value &&
                  controller.dropshippers.isEmpty) {
                return const _DropshipperAdminSkeleton();
              }

              if (controller.errorMessage.value != null &&
                  controller.dropshippers.isEmpty) {
                return _DropshipperErrorState(
                  message: controller.errorMessage.value!,
                  onRetry: controller.loadDropshippers,
                );
              }

              final allDropshippers = controller.dropshippers;
              final filteredDropshippers = controller.filteredDropshippers;

              // Live Aggregated Metrics
              final totalWalletBalance = filteredDropshippers.fold(
                0.0,
                (sum, d) => sum + d.balance,
              );
              final totalOrdersDriven = filteredDropshippers.fold(
                0,
                (sum, d) => sum + d.totalOrderCount,
              );

              return Column(
                children: [
                  // 1. Search Bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                    child: _buildSearchBar(),
                  ),

                  // Server total + "Inactive (30 days)" filter, as on the web page
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Loaded ${allDropshippers.length} of ${_formatNumber(controller.totalCount.value)} dropshippers',
                            style: TextStyle(
                              color: AppColors.homeTextColor3,
                              fontSize: 11.5,
                            ),
                          ),
                        ),
                        FilterChip(
                          avatar: Icon(
                            Icons.person_off_rounded,
                            size: 15,
                            color: controller.inactiveOnly.value
                                ? AppColors.golden
                                : AppColors.homeTextColor3,
                          ),
                          label: Text(
                            'Inactive (30 days)',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: controller.inactiveOnly.value
                                  ? AppColors.golden
                                  : AppColors.homeTextColor2,
                            ),
                          ),
                          tooltip:
                              'No order and no product click in the last 30 days',
                          selected: controller.inactiveOnly.value,
                          showCheckmark: false,
                          selectedColor: AppColors.golden.withValues(
                            alpha: .15,
                          ),
                          side: BorderSide(
                            color: controller.inactiveOnly.value
                                ? AppColors.golden
                                : Colors.white.withValues(alpha: 0.1),
                          ),
                          visualDensity: VisualDensity.compact,
                          onSelected: (_) => controller.toggleInactiveOnly(),
                        ),
                      ],
                    ),
                  ),

                  // 2. Metrics Quick Ribbon
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
                    child: _DropshipperMetricsRibbon(
                      count: filteredDropshippers.length,
                      totalBalance: totalWalletBalance,
                      totalOrders: totalOrdersDriven,
                      filterName: controller.filterLabel,
                    ),
                  ),

                  // 3. Filter Carousel Tabs
                  _buildFilterCarousel(allDropshippers),

                  const SizedBox(height: 6),

                  // 4. Dropshipper List & Infinite Scroll
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: controller.loadDropshippers,
                      color: AppColors.primaryColor,
                      backgroundColor: AppColors.secondbackgroundColor,
                      child: NotificationListener<ScrollNotification>(
                        onNotification: (notification) {
                          if (notification.metrics.extentAfter < 240) {
                            controller.loadMore();
                          }
                          return false;
                        },
                        child: filteredDropshippers.isEmpty
                            ? _buildEmptyState(allDropshippers.isEmpty)
                            : ListView.builder(
                                physics: const AlwaysScrollableScrollPhysics(
                                  parent: BouncingScrollPhysics(),
                                ),
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  4,
                                  16,
                                  24,
                                ),
                                itemCount:
                                    filteredDropshippers.length +
                                    (controller.isLoadingMore.value ? 1 : 0),
                                itemBuilder: (context, index) {
                                  if (index >= filteredDropshippers.length) {
                                    return const Padding(
                                      padding: EdgeInsets.all(16),
                                      child: Center(
                                        child: SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.2,
                                          ),
                                        ),
                                      ),
                                    );
                                  }
                                  final dropshipper =
                                      filteredDropshippers[index];
                                  return _DropshipperCard(
                                    dropshipper: dropshipper,
                                    onTap: () => _showDropshipperDetailsSheet(
                                      context,
                                      dropshipper,
                                    ),
                                  );
                                },
                              ),
                      ),
                    ),
                  ),

                  // Non-blocking error banner if new page fetch failed
                  if (controller.errorMessage.value != null &&
                      controller.dropshippers.isNotEmpty)
                    _buildErrorBanner(),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 46,
      decoration: BoxDecoration(
        color: const Color(0xFF101725),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: controller.isSearchFocused.value
              ? AppColors.greenTextColor
              : Colors.white.withValues(alpha: 0.08),
          width: controller.isSearchFocused.value ? 1.4 : 1.0,
        ),
        boxShadow: controller.isSearchFocused.value
            ? [
                BoxShadow(
                  color: AppColors.greenTextColor.withValues(alpha: 0.18),
                  blurRadius: 12,
                ),
              ]
            : [],
      ),
      child: TextField(
        controller: controller.searchController,
        focusNode: controller.searchFocusNode,
        style: TextStyle(
          color: AppColors.homeTextColor1,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        cursorColor: AppColors.greenTextColor,
        decoration: InputDecoration(
          hintText: 'Search dropshipper, business, phone, email...'.tr,
          hintStyle: TextStyle(
            color: AppColors.homeTextColor3.withValues(alpha: 0.5),
            fontSize: 13,
          ),
          prefixIcon: Icon(
            CupertinoIcons.search,
            size: 18,
            color: controller.isSearchFocused.value
                ? AppColors.greenTextColor
                : AppColors.homeTextColor3,
          ),
          suffixIcon: controller.searchQuery.value.isNotEmpty
              ? IconButton(
                  icon: Icon(
                    Icons.cancel_rounded,
                    size: 16,
                    color: AppColors.homeTextColor3,
                  ),
                  onPressed: () {
                    controller.clearSearch();
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildFilterCarousel(List<DropshipperAdminModel> all) {
    return SizedBox(
      height: 42,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        children: [
          _FilterPillTab(
            label: 'All'.tr,
            count: controller.countForFilter(DropshipperAdminFilter.all),
            color: AppColors.primaryColor,
            icon: Icons.people_alt_rounded,
            isSelected:
                controller.activeFilter.value == DropshipperAdminFilter.all,
            onTap: () => controller.selectFilter(DropshipperAdminFilter.all),
          ),
          _FilterPillTab(
            label: 'New'.tr,
            count: controller.countForFilter(DropshipperAdminFilter.waiting),
            color: AppColors.golden,
            icon: Icons.person_add_alt_1_rounded,
            isSelected:
                controller.activeFilter.value == DropshipperAdminFilter.waiting,
            onTap: () =>
                controller.selectFilter(DropshipperAdminFilter.waiting),
          ),
          _FilterPillTab(
            label: 'Active'.tr,
            count: controller.countForFilter(DropshipperAdminFilter.active),
            color: AppColors.greenTextColor,
            icon: Icons.check_circle_rounded,
            isSelected:
                controller.activeFilter.value == DropshipperAdminFilter.active,
            onTap: () => controller.selectFilter(DropshipperAdminFilter.active),
          ),
          _FilterPillTab(
            label: 'Top Sellers'.tr,
            count: controller.countForFilter(DropshipperAdminFilter.topSellers),
            color: AppColors.accentViolet,
            icon: Icons.stars_rounded,
            isSelected:
                controller.activeFilter.value ==
                DropshipperAdminFilter.topSellers,
            onTap: () =>
                controller.selectFilter(DropshipperAdminFilter.topSellers),
          ),
          _FilterPillTab(
            label: 'With Balance'.tr,
            count: controller.countForFilter(DropshipperAdminFilter.hasBalance),
            color: AppColors.accentBlue,
            icon: Icons.account_balance_wallet_rounded,
            isSelected:
                controller.activeFilter.value ==
                DropshipperAdminFilter.hasBalance,
            onTap: () =>
                controller.selectFilter(DropshipperAdminFilter.hasBalance),
          ),
          _FilterPillTab(
            label: 'Banned'.tr,
            count: controller.countForFilter(DropshipperAdminFilter.banned),
            color: AppColors.redTextColor,
            icon: Icons.block_rounded,
            isSelected:
                controller.activeFilter.value == DropshipperAdminFilter.banned,
            onTap: () => controller.selectFilter(DropshipperAdminFilter.banned),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isNoDataAtAll) {
    final waiting =
        controller.activeFilter.value == DropshipperAdminFilter.waiting;
    if (waiting && controller.isFindingWaiting.value) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2.2));
    }
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 80),
        Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            margin: const EdgeInsets.symmetric(horizontal: 32),
            decoration: BoxDecoration(
              color: const Color(0xFF101725),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: AppColors.greenTextColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.storefront_rounded,
                    color: AppColors.greenTextColor,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  controller.searchQuery.value.isNotEmpty
                      ? 'No Matching Dropshippers'.tr
                      : (isNoDataAtAll
                            ? 'No Dropshippers Found'.tr
                            : waiting
                            ? 'No new account is waiting'.tr
                            : 'No Dropshippers in this Category'.tr),
                  style: TextStyle(
                    color: AppColors.homeTextColor1,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  controller.searchQuery.value.isNotEmpty
                      ? 'Try modifying your search keywords or clear filters.'
                            .tr
                      : 'Registered dropshippers will appear here.'.tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.homeTextColor3,
                    fontSize: 12.5,
                  ),
                ),
                if (controller.searchQuery.value.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  OutlinedButton(
                    onPressed: controller.clearSearch,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.greenTextColor,
                      side: BorderSide(
                        color: AppColors.greenTextColor.withValues(alpha: 0.3),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text('Clear Search'.tr),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: AppColors.redColor.withValues(alpha: 0.9),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 18,
            color: Colors.white,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              controller.errorMessage.value!,
              style: const TextStyle(color: Colors.white, fontSize: 12),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.close_rounded,
              size: 16,
              color: Colors.white,
            ),
            onPressed: () => controller.errorMessage.value = null,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Metrics Quick Ribbon
// ---------------------------------------------------------------------------
class _DropshipperMetricsRibbon extends StatelessWidget {
  const _DropshipperMetricsRibbon({
    required this.count,
    required this.totalBalance,
    required this.totalOrders,
    required this.filterName,
  });

  final int count;
  final double totalBalance;
  final int totalOrders;
  final String filterName;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF101725),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: [
          // Filter Tag & Count
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  filterName,
                  style: TextStyle(
                    color: AppColors.greenTextColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '$count ${'Partners'.tr}',
                  style: TextStyle(
                    color: AppColors.homeTextColor1,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          Container(
            height: 26,
            width: 1,
            color: Colors.white.withValues(alpha: 0.08),
          ),

          // Total Reseller Balance
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Balance'.tr,
                    style: TextStyle(
                      color: AppColors.homeTextColor3,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _money(totalBalance),
                    style: TextStyle(
                      color: AppColors.accentBlue,
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),

          Container(
            height: 26,
            width: 1,
            color: Colors.white.withValues(alpha: 0.08),
          ),

          // Total Orders Driven
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Orders Driven'.tr,
                    style: TextStyle(
                      color: AppColors.homeTextColor3,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatNumber(totalOrders),
                    style: TextStyle(
                      color: AppColors.accentViolet,
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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

// ---------------------------------------------------------------------------
// Filter Carousel Tab Pill
// ---------------------------------------------------------------------------
class _FilterPillTab extends StatelessWidget {
  const _FilterPillTab({
    required this.label,
    required this.count,
    required this.color,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final int count;
  final Color color;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isSelected
                  ? color.withValues(alpha: 0.18)
                  : const Color(0xFF101725),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected
                    ? color
                    : Colors.white.withValues(alpha: 0.08),
                width: isSelected ? 1.4 : 1.0,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: color.withValues(alpha: 0.2),
                        blurRadius: 10,
                      ),
                    ]
                  : [],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 13,
                  color: isSelected ? color : AppColors.homeTextColor3,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? color : AppColors.homeTextColor2,
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1.5,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? color.withValues(alpha: 0.25)
                        : Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      color: isSelected ? color : AppColors.homeTextColor3,
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                    ),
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

// ---------------------------------------------------------------------------
// High-Tech Dropshipper Card
// ---------------------------------------------------------------------------
class _DropshipperCard extends StatelessWidget {
  const _DropshipperCard({required this.dropshipper, required this.onTap});

  final DropshipperAdminModel dropshipper;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final businessTitle = dropshipper.businessName.isNotEmpty
        ? dropshipper.businessName
        : (dropshipper.name.isNotEmpty
              ? dropshipper.name
              : 'Dropshipper Store'.tr);
    final isBanned = dropshipper.banned;
    final isWaiting = dropshipper.isWaiting;
    final statusColor = isWaiting
        ? AppColors.golden
        : isBanned
        ? AppColors.redTextColor
        : AppColors.greenTextColor;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF101725),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.07),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          splashColor: statusColor.withValues(alpha: 0.1),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Business Name & Status Pill
                Row(
                  children: [
                    Icon(
                      Icons.storefront_rounded,
                      size: 16,
                      color: AppColors.greenTextColor,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        businessTitle,
                        style: TextStyle(
                          color: AppColors.homeTextColor1,
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Status Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3.5,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: statusColor.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isWaiting
                                ? Icons.hourglass_top_rounded
                                : isBanned
                                ? Icons.cancel_rounded
                                : Icons.check_circle_rounded,
                            size: 11,
                            color: statusColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isWaiting
                                ? 'New'.tr
                                : isBanned
                                ? 'Banned'.tr
                                : 'Active'.tr,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Middle Row: Dropshipper details & Avatar
                Row(
                  children: [
                    // Squircle Avatar
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            const Color(0xFF162820),
                            const Color(0xFF0F1B15),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.greenTextColor.withValues(
                            alpha: 0.4,
                          ),
                          width: 1.2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          businessTitle.characters.first.toUpperCase(),
                          style: TextStyle(
                            color: AppColors.greenTextColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Personal & Contact Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  dropshipper.name.isNotEmpty
                                      ? dropshipper.name
                                      : 'Anonymous Partner'.tr,
                                  style: TextStyle(
                                    color: AppColors.homeTextColor2,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (dropshipper.whatsappConsent) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: AppColors.greenTextColor.withValues(
                                      alpha: 0.15,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.chat_bubble_rounded,
                                    size: 11,
                                    color: AppColors.greenTextColor,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(
                                CupertinoIcons.phone,
                                size: 11,
                                color: AppColors.homeTextColor3,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  [
                                    dropshipper.phone.isNotEmpty
                                        ? dropshipper.phone
                                        : 'No phone'.tr,
                                    if (dropshipper.email.isNotEmpty)
                                      dropshipper.email,
                                  ].join(' · '),
                                  style: TextStyle(
                                    color: AppColors.homeTextColor3,
                                    fontSize: 11.5,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                Divider(color: Colors.white.withValues(alpha: 0.06), height: 1),
                const SizedBox(height: 10),

                // Bottom Row: Orders count + Wallet Balance
                Row(
                  children: [
                    // Total Orders Tag
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3.5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentViolet.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.receipt_long_rounded,
                            size: 12,
                            color: AppColors.accentViolet,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${_formatNumber(dropshipper.totalOrderCount)} ${'Orders'.tr}',
                            style: TextStyle(
                              color: AppColors.accentViolet,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8),

                    // ID Badge
                    Text(
                      '#${dropshipper.id}',
                      style: TextStyle(
                        color: AppColors.homeTextColor3,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Balance Display
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Balance'.tr,
                            style: TextStyle(
                              color: AppColors.homeTextColor3,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            _money(dropshipper.balance),
                            style: TextStyle(
                              color: dropshipper.balance < 0
                                  ? AppColors.redTextColor
                                  : dropshipper.balance > 0
                                  ? AppColors.greenTextColor
                                  : AppColors.homeTextColor2,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (dropshipper.hasLedger)
                            Text(
                              'Withdrawable ${_money(dropshipper.availableBalance)}'
                              '${dropshipper.pendingReserved > 0 ? ' · Held ${_money(dropshipper.pendingReserved)}' : ''}',
                              style: TextStyle(
                                color: AppColors.homeTextColor3,
                                fontSize: 10,
                              ),
                              textAlign: TextAlign.end,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // Activity + joined date; two lines on a narrow phone
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _ClicksBadge(dropshipper: dropshipper),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 11,
                            color: AppColors.homeTextColor3,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Joined ${_date(dropshipper.createdAt)}',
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

                const SizedBox(height: 10),

                // Actions: call, WhatsApp, activate or status switch
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Wrap(
                        spacing: 8,
                        children: [
                          if (dropshipper.phone.isNotEmpty)
                            _CardAction(
                              icon: Icons.phone_rounded,
                              label: 'Call'.tr,
                              color: AppColors.accentBlue,
                              onTap: () => _callNumber(dropshipper.phone),
                            ),
                          if (_whatsAppUri(dropshipper.whatsappPhone) != null)
                            _CardAction(
                              icon: Icons.chat_rounded,
                              label: 'WhatsApp',
                              color: const Color(0xFF25D366),
                              onTap: () =>
                                  _openWhatsApp(dropshipper.whatsappPhone),
                            ),
                        ],
                      ),
                      _BanSwitch(dropshipper: dropshipper),
                    ],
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

class _CardAction extends StatelessWidget {
  const _CardAction({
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
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClicksBadge extends StatelessWidget {
  const _ClicksBadge({required this.dropshipper});

  final DropshipperAdminModel dropshipper;

  @override
  Widget build(BuildContext context) {
    final count = dropshipper.productClicksCount;
    final color = count > 0 ? AppColors.golden : AppColors.homeTextColor3;
    return Tooltip(
      message: dropshipper.lastProductClickAt.isEmpty
          ? 'No product clicks yet'
          : 'Last click ${_date(dropshipper.lastProductClickAt)}',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.ads_click_rounded, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            '${_formatNumber(count)} clicks'
            '${dropshipper.lastProductClickAt.isEmpty ? '' : ' · last ${_date(dropshipper.lastProductClickAt)}'}',
            style: TextStyle(color: color, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

/// Ban / unban toggle, same as the web page's status switch. A new account
/// gets an Activate button instead.
class _BanSwitch extends StatelessWidget {
  const _BanSwitch({required this.dropshipper, this.expanded = false});

  final DropshipperAdminModel dropshipper;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DropshipperAdminController>();
    return Obx(() {
      final busy = controller.banUpdatingId.value == dropshipper.id;
      // Read the live row so the switch updates after a change.
      final current =
          controller.dropshippers.firstWhereOrNull(
            (d) => d.id == dropshipper.id,
          ) ??
          dropshipper;
      final banned = current.banned;
      final color = banned ? AppColors.redTextColor : AppColors.greenTextColor;
      if (current.isWaiting) {
        return FilledButton.icon(
          onPressed: busy
              ? null
              : () => _confirmToggleBan(
                  context,
                  controller,
                  current,
                  inSheet: expanded,
                ),
          icon: busy
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.check_circle_rounded, size: 16),
          label: Text('Activate'.tr),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.greenTextColor,
            foregroundColor: AppColors.textColorBlack,
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
        );
      }
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (busy)
            const Padding(
              padding: EdgeInsets.only(right: 6),
              child: SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          Text(
            banned ? 'Banned'.tr : 'Active'.tr,
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          Transform.scale(
            scale: 0.8,
            child: Switch(
              // On = active, like a normal "enabled" switch.
              value: !banned,
              activeThumbColor: AppColors.greenTextColor,
              inactiveThumbColor: AppColors.redTextColor,
              inactiveTrackColor: AppColors.redTextColor.withValues(alpha: .25),
              onChanged: busy
                  ? null
                  : (_) => _confirmToggleBan(
                      context,
                      controller,
                      current,
                      inSheet: expanded,
                    ),
            ),
          ),
        ],
      );
    });
  }
}

/// Sends the welcome message again; only for an active account.
class _WelcomeAgainButton extends StatelessWidget {
  const _WelcomeAgainButton({required this.dropshipper});

  final DropshipperAdminModel dropshipper;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DropshipperAdminController>();
    return Obx(() {
      final current =
          controller.dropshippers.firstWhereOrNull(
            (d) => d.id == dropshipper.id,
          ) ??
          dropshipper;
      if (current.banned) return const SizedBox.shrink();
      return Align(
        alignment: Alignment.centerRight,
        child: TextButton.icon(
          onPressed: () => showWelcomeMessage(
            userId: current.id,
            name: current.name,
            phone: current.whatsappPhone,
          ),
          icon: const Icon(Icons.waving_hand_rounded, size: 16),
          label: Text('Welcome message'.tr),
          style: TextButton.styleFrom(foregroundColor: const Color(0xFF25D366)),
        ),
      );
    });
  }
}

Future<void> _confirmToggleBan(
  BuildContext context,
  DropshipperAdminController controller,
  DropshipperAdminModel user, {
  bool inSheet = false,
}) async {
  final banning = !user.banned;
  final name = user.name.isNotEmpty ? user.name : '#${user.id}';
  final ok = await Get.dialog<bool>(
    AlertDialog(
      backgroundColor: AppColors.secondbackgroundColor,
      title: Text(
        banning ? 'Ban dropshipper?' : 'Activate dropshipper?',
        style: TextStyle(color: AppColors.homeTextColor1),
      ),
      content: Text(
        banning
            ? '$name will not be able to use their account until reactivated.'
            : '$name will be able to log in and place orders. The system '
                  'tells them by SMS, and then you can send the welcome '
                  'message on WhatsApp.',
        style: TextStyle(color: AppColors.homeTextColor2),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(result: false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: banning
                ? AppColors.redTextColor
                : AppColors.greenTextColor,
            foregroundColor: AppColors.textColorBlack,
          ),
          onPressed: () => Get.back(result: true),
          child: Text(banning ? 'Ban' : 'Activate'),
        ),
      ],
    ),
  );
  if (ok != true) return;
  final error = await controller.toggleBan(user);
  if (error == null && !banning) {
    if (inSheet) Get.back<void>(); // the profile still shows the old status
    // No snackbar here: it would take the sheet's first "close".
    return showWelcomeMessage(
      userId: user.id,
      name: user.name,
      phone: user.whatsappPhone,
      justActivated: true,
    );
  }
  Get.rawSnackbar(
    message: error ?? '"$name" has been banned',
    backgroundColor: error == null
        ? const Color(0xFF142030)
        : AppColors.redTextColor.withValues(alpha: .9),
    margin: const EdgeInsets.all(16),
    borderRadius: 12,
    duration: const Duration(seconds: 2),
  );
}

// ---------------------------------------------------------------------------
// Advanced Dropshipper Details Bottom Sheet
// ---------------------------------------------------------------------------
void _showDropshipperDetailsSheet(
  BuildContext context,
  DropshipperAdminModel dropshipper,
) {
  final isBanned = dropshipper.banned;
  final isWaiting = dropshipper.isWaiting;
  final statusColor = isWaiting
      ? AppColors.golden
      : isBanned
      ? AppColors.redTextColor
      : AppColors.greenTextColor;
  final businessTitle = dropshipper.businessName.isNotEmpty
      ? dropshipper.businessName
      : (dropshipper.name.isNotEmpty
            ? dropshipper.name
            : 'Dropshipper Store'.tr);

  Get.bottomSheet(
    Container(
      decoration: BoxDecoration(
        color: const Color(0xFF101725),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag Handle
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.homeTextColor3.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // Sheet Header: Store Name + ID + Copy
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dropshipper Profile'.tr,
                          style: TextStyle(
                            color: AppColors.homeTextColor3,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          businessTitle,
                          style: TextStyle(
                            color: AppColors.homeTextColor1,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.copy_rounded,
                      size: 18,
                      color: AppColors.primaryLightColor,
                    ),
                    tooltip: 'Copy ID'.tr,
                    onPressed: () =>
                        _copy(context, '${dropshipper.id}', 'Dropshipper ID'),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Operational Status Banner
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        isWaiting
                            ? Icons.hourglass_top_rounded
                            : isBanned
                            ? Icons.block_rounded
                            : Icons.verified_user_rounded,
                        color: statusColor,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isWaiting
                                ? 'New account, waiting for activation'.tr
                                : isBanned
                                ? 'Account Restricted / Banned'.tr
                                : 'Active Dropship Partner'.tr,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Joined: ${_date(dropshipper.createdAt)}',
                            style: TextStyle(
                              color: AppColors.homeTextColor2,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '#ID ${dropshipper.id}',
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // Status change (ban / activate)
              Container(
                padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF0C131D),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Account status'.tr,
                        style: TextStyle(
                          color: AppColors.homeTextColor2,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    _BanSwitch(dropshipper: dropshipper, expanded: true),
                  ],
                ),
              ),
              _WelcomeAgainButton(dropshipper: dropshipper),

              const SizedBox(height: 16),

              // 2x2 Financial & Activity Grid
              Row(
                children: [
                  Expanded(
                    child: _DetailStatBox(
                      label: 'Wallet Balance'.tr,
                      value: _money(dropshipper.balance),
                      accentColor: AppColors.greenTextColor,
                      icon: Icons.account_balance_wallet_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _DetailStatBox(
                      label: 'Withdrawable'.tr,
                      value: _money(dropshipper.availableBalance),
                      accentColor: AppColors.primaryColor,
                      icon: Icons.savings_rounded,
                    ),
                  ),
                ],
              ),
              if (dropshipper.hasLedger)
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 4),
                  child: Text(
                    'Credit ${_money(dropshipper.totalCredit)} − Debit ${_money(dropshipper.totalDebit)}'
                    '${dropshipper.pendingReserved > 0 ? ' · Held in withdrawals ${_money(dropshipper.pendingReserved)}' : ''}',
                    style: TextStyle(
                      color: AppColors.homeTextColor3,
                      fontSize: 11,
                    ),
                  ),
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _DetailStatBox(
                      label: 'Product Clicks'.tr,
                      value: _formatNumber(dropshipper.productClicksCount),
                      accentColor: AppColors.golden,
                      icon: Icons.ads_click_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _DetailStatBox(
                      label: 'Orders Driven'.tr,
                      value: _formatNumber(dropshipper.totalOrderCount),
                      accentColor: AppColors.accentViolet,
                      icon: Icons.receipt_long_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _DetailStatBox(
                      label: 'Remaining Uploads'.tr,
                      value: '${dropshipper.remainingUploads}',
                      accentColor: AppColors.accentBlue,
                      icon: Icons.cloud_upload_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _DetailStatBox(
                      label: 'WhatsApp Alert'.tr,
                      value: dropshipper.whatsappConsent
                          ? 'Opted In'.tr
                          : 'No'.tr,
                      accentColor: dropshipper.whatsappConsent
                          ? AppColors.greenTextColor
                          : AppColors.homeTextColor3,
                      icon: Icons.chat_rounded,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Contact & Merchant Details Card
              _SectionTitle(
                'Merchant Details & Contact'.tr,
                Icons.contact_mail_rounded,
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF0C131D),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                ),
                child: Column(
                  children: [
                    // Personal Name
                    _DetailItemRow(
                      icon: CupertinoIcons.person_fill,
                      label: 'Personal Name'.tr,
                      value: _display(dropshipper.name),
                      iconColor: AppColors.primaryColor,
                    ),

                    const Divider(height: 16),

                    // Phone Number with Call & WhatsApp Actions
                    Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: AppColors.greenTextColor.withValues(
                              alpha: 0.14,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            CupertinoIcons.phone_fill,
                            size: 15,
                            color: AppColors.greenTextColor,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Phone Number'.tr,
                                style: TextStyle(
                                  color: AppColors.homeTextColor3,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                _display(dropshipper.phone),
                                style: TextStyle(
                                  color: AppColors.homeTextColor1,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (dropshipper.phone.isNotEmpty) ...[
                          IconButton(
                            icon: Icon(
                              Icons.phone_rounded,
                              size: 18,
                              color: AppColors.greenTextColor,
                            ),
                            tooltip: 'Call'.tr,
                            onPressed: () => _callNumber(dropshipper.phone),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.chat_rounded,
                              size: 18,
                              color: AppColors.greenTextColor,
                            ),
                            tooltip: 'WhatsApp'.tr,
                            onPressed: () =>
                                _openWhatsApp(dropshipper.whatsappPhone),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.copy_rounded,
                              size: 16,
                              color: AppColors.homeTextColor3,
                            ),
                            tooltip: 'Copy'.tr,
                            onPressed: () =>
                                _copy(context, dropshipper.phone, 'Phone'),
                          ),
                        ],
                      ],
                    ),

                    const Divider(height: 16),

                    // Email Address
                    Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: AppColors.accentBlue.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            CupertinoIcons.mail_solid,
                            size: 15,
                            color: AppColors.accentBlue,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Email Address'.tr,
                                style: TextStyle(
                                  color: AppColors.homeTextColor3,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                _display(dropshipper.email),
                                style: TextStyle(
                                  color: AppColors.homeTextColor1,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (dropshipper.email.isNotEmpty)
                          IconButton(
                            icon: Icon(
                              Icons.copy_rounded,
                              size: 16,
                              color: AppColors.homeTextColor3,
                            ),
                            tooltip: 'Copy Email'.tr,
                            onPressed: () =>
                                _copy(context, dropshipper.email, 'Email'),
                          ),
                      ],
                    ),

                    const Divider(height: 16),

                    // Address / Location
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: AppColors.accentViolet.withValues(
                              alpha: 0.14,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.location_on_rounded,
                            size: 15,
                            color: AppColors.accentViolet,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Business Address'.tr,
                                style: TextStyle(
                                  color: AppColors.homeTextColor3,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _display(dropshipper.address),
                                style: TextStyle(
                                  color: AppColors.homeTextColor2,
                                  fontSize: 12.5,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (dropshipper.address.isNotEmpty)
                          IconButton(
                            icon: Icon(
                              Icons.copy_rounded,
                              size: 16,
                              color: AppColors.homeTextColor3,
                            ),
                            tooltip: 'Copy Address'.tr,
                            onPressed: () =>
                                _copy(context, dropshipper.address, 'Address'),
                          ),
                      ],
                    ),

                    if (dropshipper.referralCode != null &&
                        dropshipper.referralCode!.isNotEmpty) ...[
                      const Divider(height: 16),
                      _DetailItemRow(
                        icon: Icons.card_giftcard_rounded,
                        label: 'Referral Code'.tr,
                        value: dropshipper.referralCode!,
                        iconColor: AppColors.golden,
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // Action Buttons Row
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          _copyDropshipperSummary(context, dropshipper),
                      icon: const Icon(Icons.share_rounded, size: 16),
                      label: Text('Share Profile'.tr),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.greenTextColor,
                        side: BorderSide(
                          color: AppColors.greenTextColor.withValues(
                            alpha: 0.3,
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Get.back(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.greenTextColor,
                        foregroundColor: AppColors.textColorBlack,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Done'.tr,
                        style: const TextStyle(fontWeight: FontWeight.bold),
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
    isScrollControlled: true,
  );
}

class _DetailItemRow extends StatelessWidget {
  const _DetailItemRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 15, color: iconColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: AppColors.homeTextColor3,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  color: AppColors.homeTextColor1,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, this.icon);

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.greenTextColor),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: AppColors.homeTextColor2,
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.3,
            ),
          ),
        ),
      ],
    );
  }
}

class _DetailStatBox extends StatelessWidget {
  const _DetailStatBox({
    required this.label,
    required this.value,
    required this.accentColor,
    required this.icon,
  });

  final String label;
  final String value;
  final Color accentColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0C131D),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentColor.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: accentColor),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: AppColors.homeTextColor3,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: accentColor,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shimmer Skeleton Loading
// ---------------------------------------------------------------------------
class _DropshipperAdminSkeleton extends StatelessWidget {
  const _DropshipperAdminSkeleton();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF101725),
      highlightColor: const Color(0xFF1B283D),
      child: Column(
        children: [
          // Search Bar skeleton
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Container(
              height: 46,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          // Metric Ribbon skeleton
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
            child: Container(
              height: 54,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          // Filter Tabs skeleton
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (int i = 0; i < 4; i++)
                  Container(
                    width: 95,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Cards skeleton
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: 4,
              itemBuilder: (_, __) => Container(
                height: 140,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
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
// Error & Retry State
// ---------------------------------------------------------------------------
class _DropshipperErrorState extends StatelessWidget {
  const _DropshipperErrorState({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: const Color(0xFF101725),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.4),
                blurRadius: 28,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.redTextColor.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.redTextColor.withValues(alpha: 0.3),
                  ),
                ),
                child: Icon(
                  CupertinoIcons.exclamationmark_triangle_fill,
                  size: 28,
                  color: AppColors.redTextColor,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Dropshippers Unavailable'.tr,
                style: TextStyle(
                  color: AppColors.homeTextColor1,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.homeTextColor3,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 22),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primaryColor,
                      AppColors.primarydeepLightColor,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryColor.withValues(alpha: 0.3),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onRetry,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.refresh_rounded,
                            size: 18,
                            color: AppColors.textColorBlack,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Retry'.tr,
                            style: TextStyle(
                              color: AppColors.textColorBlack,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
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
// Helpers & Utilities
// ---------------------------------------------------------------------------
String _display(String value) =>
    value.trim().isEmpty ? 'Not provided'.tr : value;

String _date(String value) {
  final date = DateTime.tryParse(value);
  if (date == null) return _display(value);
  return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}

String _money(double amount) {
  final parts = amount.toStringAsFixed(2).split('.');
  final wholePart = parts[0];
  final decimalPart = parts[1];
  final regExp = RegExp(r'\B(?=(\d{3})+(?!\d))');
  final formattedWhole = wholePart.replaceAll(regExp, ',');
  return '৳$formattedWhole.$decimalPart';
}

String _formatNumber(num value) {
  final regExp = RegExp(r'\B(?=(\d{3})+(?!\d))');
  return value.toString().replaceAll(regExp, ',');
}

void _copy(BuildContext context, String text, String label) {
  Clipboard.setData(ClipboardData(text: text));
  Get.rawSnackbar(
    titleText: Text(
      'Copied to Clipboard'.tr,
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
        fontSize: 13,
      ),
    ),
    messageText: Text(
      '$label: "$text"',
      style: TextStyle(color: AppColors.homeTextColor2, fontSize: 12),
    ),
    backgroundColor: const Color(0xFF142030),
    borderColor: AppColors.greenTextColor.withValues(alpha: 0.35),
    borderWidth: 1.2,
    borderRadius: 14,
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    snackPosition: SnackPosition.BOTTOM,
    duration: const Duration(seconds: 2),
    icon: Icon(
      Icons.check_circle_rounded,
      color: AppColors.greenTextColor,
      size: 24,
    ),
  );
}

void _copyDropshipperSummary(
  BuildContext context,
  DropshipperAdminModel dropshipper,
) {
  final summary =
      '''
Dropship Partner Profile
------------------------
Business: ${dropshipper.businessName.isNotEmpty ? dropshipper.businessName : dropshipper.name}
ID: #${dropshipper.id}
Personal Name: ${dropshipper.name}
Phone: ${dropshipper.phone}
Email: ${dropshipper.email}
Address: ${dropshipper.address}
Wallet Balance: ${_money(dropshipper.balance)}
Total Orders: ${dropshipper.totalOrderCount}
Status: ${dropshipper.isWaiting
          ? 'New'
          : dropshipper.banned
          ? 'Banned'
          : 'Active'}
Joined: ${_date(dropshipper.createdAt)}
''';

  _copy(context, summary.trim(), 'Partner Summary');
}

Future<void> _callNumber(String phone) async {
  final cleanPhone = phone.replaceAll(RegExp(r'[^0-9+]'), '');
  if (cleanPhone.isEmpty) return;
  await _launch(Uri.parse('tel:$cleanPhone'));
}

/// Same rule as the web `formatWhatsAppUrl`: 01XXXXXXXXX → 8801XXXXXXXXX,
/// 1XXXXXXXXX → 8801XXXXXXXXX, anything else used as typed.
Uri? _whatsAppUri(String phone) {
  var digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return null;
  if (digits.length == 11 && digits.startsWith('01')) {
    digits = '88$digits';
  } else if (digits.length == 10 && digits.startsWith('1')) {
    digits = '880$digits';
  }
  return Uri.parse('https://wa.me/$digits');
}

Future<void> _openWhatsApp(String phone) async {
  final uri = _whatsAppUri(phone);
  if (uri == null) return;
  await _launch(uri);
}

// canLaunchUrl needs <queries> entries on Android 11+, so launch directly
// and report a failure instead.
Future<void> _launch(Uri uri) async {
  try {
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (opened) return;
  } catch (_) {
    // fall through
  }
  Get.rawSnackbar(
    message:
        'Could not open ${uri.scheme == 'tel' ? 'the dialer' : 'WhatsApp'}',
    margin: const EdgeInsets.all(16),
    borderRadius: 12,
  );
}

class _DarkAmbientGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.02)
      ..strokeWidth = 1.0;

    const double step = 32.0;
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
