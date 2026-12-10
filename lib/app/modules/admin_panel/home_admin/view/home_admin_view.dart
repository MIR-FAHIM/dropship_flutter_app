import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../common/Color.dart';
import '../controller/home_admin_controller.dart';
import '../model/dashboard_admin.dart';

class HomeAdminView extends GetView<HomeAdminController> {
  const HomeAdminView({super.key});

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

          // Top-right Glowing Radial Orb (Teal)
          Positioned(
            top: -80,
            right: -80,
            child: IgnorePointer(
              child: Container(
                width: 280,
                height: 280,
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

          // Bottom-left Glowing Radial Orb (Violet)
          Positioned(
            bottom: -60,
            left: -60,
            child: IgnorePointer(
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.accentViolet.withValues(alpha: 0.09),
                      AppColors.accentViolet.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Main Reactive Content
          SafeArea(
            child: Obx(() {
              final metrics = controller.dashboard.value;
              if (controller.isLoading.value && metrics == null) {
                return const _HomeAdminSkeleton();
              }

              if (controller.errorMessage.value != null && metrics == null) {
                return _DashboardError(
                  message: controller.errorMessage.value!,
                  onRetry: controller.loadDashboard,
                );
              }

              if (metrics == null) {
                return _DashboardError(
                  message: 'Dashboard metrics are not available.'.tr,
                  onRetry: controller.loadDashboard,
                );
              }

              final adminName =
                  controller.adminAccess.value?.user?.name ?? 'Administrator';
              final adminRole =
                  controller.adminAccess.value?.role ?? 'Super Admin';

              return RefreshIndicator(
                onRefresh: controller.loadDashboard,
                color: AppColors.primaryColor,
                backgroundColor: AppColors.secondbackgroundColor,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                  children: [
                    // 1. Header & Live System Status
                    _AdminWelcomeHeader(
                      adminName: adminName,
                      adminRole: adminRole,
                      onRefresh: controller.loadDashboard,
                    ),

                    const SizedBox(height: 16),

                    // 2. Quick Navigation Ribbon
                    _QuickNavRibbon(onNavigateTab: controller.navigateToTab),

                    const SizedBox(height: 18),

                    // 3. Revenue Command Center (Hero Card)
                    _RevenueHeroCard(metrics: metrics),

                    // 4. Last 7 Days Interactive Sales Trend
                    if (metrics.last7DaysBreakdown.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      _SectionHeader(
                        title: 'Sales Trend · Last 7 Days'.tr,
                        subtitle: 'Daily volume & peak performance velocity'.tr,
                        icon: Icons.trending_up_rounded,
                        accentColor: AppColors.primaryColor,
                      ),
                      const SizedBox(height: 10),
                      _SalesTrendVisualizer(days: metrics.last7DaysBreakdown),
                    ],

                    const SizedBox(height: 24),

                    // 5. Ecosystem & Marketplace Stakeholders
                    _SectionHeader(
                      title: 'Platform Network'.tr,
                      subtitle: 'Active participants across the ecosystem'.tr,
                      icon: Icons.hub_rounded,
                      accentColor: AppColors.accentBlue,
                    ),
                    const SizedBox(height: 10),
                    _EcosystemMatrix(
                      metrics: metrics,
                      onNavigateTab: controller.navigateToTab,
                    ),

                    const SizedBox(height: 24),

                    // 6. Commerce & Inventory Engine
                    _SectionHeader(
                      title: 'Commerce Engine'.tr,
                      subtitle: 'Catalog volume & active shopping sessions'.tr,
                      icon: Icons.inventory_2_rounded,
                      accentColor: const Color(0xFFFB923C),
                    ),
                    const SizedBox(height: 10),
                    _CommerceEngineGrid(
                      metrics: metrics,
                      onNavigateTab: controller.navigateToTab,
                    ),

                    // 7. Orders Fulfillment & Lifecycle
                    if (metrics.orders != null) ...[
                      const SizedBox(height: 24),
                      _SectionHeader(
                        title: 'Fulfillment & Orders'.tr,
                        subtitle: 'Status breakdown & delivery pipeline'.tr,
                        icon: Icons.receipt_long_rounded,
                        accentColor: AppColors.accentViolet,
                        trailing: _HeaderActionLink(
                          label: 'View Orders'.tr,
                          onTap: () => controller.navigateToTab(2),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _OrdersHealthCard(orders: metrics.orders!),
                    ],

                    // 8. Growth & Momentum Analytics
                    if (metrics.growth != null) ...[
                      const SizedBox(height: 24),
                      _SectionHeader(
                        title: 'Growth & Velocity'.tr,
                        subtitle: 'Comparative period-over-period expansion'.tr,
                        icon: Icons.insights_rounded,
                        accentColor: AppColors.greenTextColor,
                      ),
                      const SizedBox(height: 10),
                      _GrowthAnalyticsCard(
                        growth: metrics.growth!,
                        showWeek: controller.showGrowthWeek.value,
                        onTogglePeriod: controller.toggleGrowthPeriod,
                      ),
                    ],

                    const SizedBox(height: 20),
                  ],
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
// 1. Admin Welcome Header & Live Status
// ---------------------------------------------------------------------------
class _AdminWelcomeHeader extends StatelessWidget {
  const _AdminWelcomeHeader({
    required this.adminName,
    required this.adminRole,
    required this.onRefresh,
  });

  final String adminName;
  final String adminRole;
  final Future<void> Function() onRefresh;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning'.tr;
    if (hour < 17) return 'Good afternoon'.tr;
    return 'Good evening'.tr;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF101725).withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          // Admin Squircle Avatar with glowing border
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1E2B3E), Color(0xFF101826)],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.primaryColor.withValues(alpha: 0.5),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryColor.withValues(alpha: 0.2),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Center(
              child: Text(
                adminName.isNotEmpty
                    ? adminName.characters.first.toUpperCase()
                    : 'A',
                style: TextStyle(
                  color: AppColors.primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
          ),

          const SizedBox(width: 14),

          // Greeting & Name
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      _greeting(),
                      style: TextStyle(
                        color: AppColors.homeTextColor3,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: AppColors.primaryColor.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Text(
                        adminRole.toUpperCase(),
                        style: TextStyle(
                          color: AppColors.primaryLightColor,
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  adminName,
                  style: TextStyle(
                    color: AppColors.homeTextColor1,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          // Pulse Live Status & Refresh
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.greenTextColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.greenTextColor.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: AppColors.greenTextColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.greenTextColor.withValues(
                              alpha: 0.8,
                            ),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'LIVE'.tr,
                      style: TextStyle(
                        color: AppColors.greenTextColor,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                icon: Icon(
                  Icons.refresh_rounded,
                  size: 19,
                  color: AppColors.primaryLightColor,
                ),
                tooltip: 'Refresh metrics'.tr,
                onPressed: onRefresh,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2. Quick Navigation Ribbon
// ---------------------------------------------------------------------------
class _QuickNavRibbon extends StatelessWidget {
  const _QuickNavRibbon({required this.onNavigateTab});

  final void Function(int) onNavigateTab;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          _NavChip(
            label: 'Orders'.tr,
            icon: Icons.receipt_long_rounded,
            color: AppColors.accentViolet,
            onTap: () => onNavigateTab(2),
          ),
          const SizedBox(width: 8),
          _NavChip(
            label: 'Dropshippers'.tr,
            icon: Icons.local_shipping_rounded,
            color: AppColors.greenTextColor,
            onTap: () => onNavigateTab(1),
          ),
          const SizedBox(width: 8),
          _NavChip(
            label: 'Vendors'.tr,
            icon: Icons.storefront_rounded,
            color: AppColors.accentBlue,
            onTap: () => onNavigateTab(3),
          ),
          const SizedBox(width: 8),
          _NavChip(
            label: 'Profile'.tr,
            icon: Icons.person_rounded,
            color: AppColors.primaryColor,
            onTap: () => onNavigateTab(4),
          ),
        ],
      ),
    );
  }
}

class _NavChip extends StatelessWidget {
  const _NavChip({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFF101725),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.25)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: AppColors.homeTextColor2,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 10,
                color: AppColors.homeTextColor3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 3. Revenue Command Center (Hero Card)
// ---------------------------------------------------------------------------
class _RevenueHeroCard extends StatelessWidget {
  const _RevenueHeroCard({required this.metrics});

  final DashboardAdmin metrics;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF142032), Color(0xFF0F1826)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.primaryColor.withValues(alpha: 0.22),
          width: 1.3,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withValues(alpha: 0.12),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 20,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Title badge & period
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(
                      Icons.account_balance_wallet_rounded,
                      color: AppColors.primaryColor,
                      size: 17,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'TOTAL GROSS REVENUE'.tr,
                    style: TextStyle(
                      color: AppColors.primaryLightColor,
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.1,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
                child: Text(
                  '30 Days'.tr,
                  style: TextStyle(
                    color: AppColors.homeTextColor3,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Big Currency Headline
          Text(
            _formatMoney(metrics.totalSell),
            style: TextStyle(
              color: AppColors.homeTextColor1,
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            'Aggregated sales volume across all dropshippers & vendors'.tr,
            style: TextStyle(color: AppColors.homeTextColor3, fontSize: 12.5),
          ),

          const SizedBox(height: 20),
          Divider(color: Colors.white.withValues(alpha: 0.08), height: 1),
          const SizedBox(height: 16),

          // 3 Velocity Chips (Today, Yesterday, 7-Day)
          Row(
            children: [
              Expanded(
                child: _VelocityPill(
                  label: 'Today'.tr,
                  value: _formatMoney(metrics.todaySell),
                  icon: Icons.bolt_rounded,
                  accentColor: AppColors.primaryColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _VelocityPill(
                  label: 'Yesterday'.tr,
                  value: _formatMoney(metrics.yesterdaySell),
                  icon: Icons.history_rounded,
                  accentColor: AppColors.accentBlue,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _VelocityPill(
                  label: '7-Day Run'.tr,
                  value: _formatMoney(metrics.last7DaysSell),
                  icon: Icons.trending_up_rounded,
                  accentColor: AppColors.accentViolet,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VelocityPill extends StatelessWidget {
  const _VelocityPill({
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0C1420),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 13, color: accentColor),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: AppColors.homeTextColor3,
                    fontSize: 10.5,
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
              color: AppColors.homeTextColor1,
              fontSize: 12.5,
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
// 4. Last 7 Days Interactive Sales Trend Visualizer
// ---------------------------------------------------------------------------
class _SalesTrendVisualizer extends StatelessWidget {
  const _SalesTrendVisualizer({required this.days});

  final List<SalesDayAdmin> days;

  @override
  Widget build(BuildContext context) {
    final maxSale = days.map((e) => e.total).fold(0.0, math.max);
    final total7 = days.map((e) => e.total).fold(0.0, (a, b) => a + b);
    final avg7 = days.isNotEmpty ? total7 / days.length : 0.0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF101725),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Meta Summary
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daily Velocity'.tr,
                    style: TextStyle(
                      color: AppColors.homeTextColor2,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '7-day aggregate: ${_formatMoney(total7)}',
                    style: TextStyle(
                      color: AppColors.homeTextColor3,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.primaryColor.withValues(alpha: 0.25),
                  ),
                ),
                child: Text(
                  'Avg: ${_formatMoney(avg7)}/day',
                  style: TextStyle(
                    color: AppColors.primaryLightColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // Visual Bar Chart
          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (int i = 0; i < days.length; i++)
                  Expanded(
                    child: _BarColumn(
                      day: days[i],
                      maxSale: maxSale > 0 ? maxSale : 1.0,
                      isPeak: maxSale > 0 && days[i].total == maxSale,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BarColumn extends StatelessWidget {
  const _BarColumn({
    required this.day,
    required this.maxSale,
    required this.isPeak,
  });

  final SalesDayAdmin day;
  final double maxSale;
  final bool isPeak;

  String _cleanDate(String raw) {
    if (raw.length >= 5) {
      // Typically '2026-11-14' -> '11/14' or '14 Nov'
      final parts = raw.split('-');
      if (parts.length == 3) {
        return '${parts[1]}/${parts[2]}';
      }
    }
    return raw;
  }

  @override
  Widget build(BuildContext context) {
    final heightRatio = (day.total / maxSale).clamp(0.08, 1.0);

    return Tooltip(
      message: '${day.date}\n${_formatMoney(day.total)}',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            // Peak Crown or Dot
            if (isPeak)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Icon(
                  Icons.star_rounded,
                  size: 13,
                  color: AppColors.golden,
                ),
              ),

            // Bar Body
            Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  heightFactor: heightRatio,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: isPeak
                            ? [AppColors.golden, AppColors.primaryColor]
                            : [
                                AppColors.primaryColor,
                                AppColors.primarydeepLightColor.withValues(
                                  alpha: 0.3,
                                ),
                              ],
                      ),
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: isPeak
                          ? [
                              BoxShadow(
                                color: AppColors.golden.withValues(alpha: 0.35),
                                blurRadius: 8,
                                offset: const Offset(0, -2),
                              ),
                            ]
                          : [],
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Date Label
            Text(
              _cleanDate(day.date),
              style: TextStyle(
                color: isPeak ? AppColors.golden : AppColors.homeTextColor3,
                fontSize: 10,
                fontWeight: isPeak ? FontWeight.bold : FontWeight.w500,
              ),
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 5. Ecosystem & Marketplace Stakeholders (Matrix Grid)
// ---------------------------------------------------------------------------
class _EcosystemMatrix extends StatelessWidget {
  const _EcosystemMatrix({required this.metrics, required this.onNavigateTab});

  final DashboardAdmin metrics;
  final void Function(int) onNavigateTab;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 10) / 2;

        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            // Dropshippers Card
            SizedBox(
              width: cardWidth,
              child: _StakeholderCard(
                title: 'Dropshippers'.tr,
                count: metrics.totalDropshipper,
                subtitle: 'Active distributors'.tr,
                icon: Icons.local_shipping_rounded,
                accentColor: AppColors.greenTextColor,
                gradient: const [Color(0xFF0F261F), Color(0xFF0B1915)],
                onTap: () => onNavigateTab(1),
              ),
            ),

            // Vendors Card
            SizedBox(
              width: cardWidth,
              child: _StakeholderCard(
                title: 'Vendors'.tr,
                count: metrics.totalVendor,
                subtitle: 'Verified suppliers'.tr,
                icon: Icons.storefront_rounded,
                accentColor: AppColors.accentBlue,
                gradient: const [Color(0xFF0E2235), Color(0xFF0A1826)],
                onTap: () => onNavigateTab(3),
              ),
            ),

            // Customers Card
            SizedBox(
              width: cardWidth,
              child: _StakeholderCard(
                title: 'Customers'.tr,
                count: metrics.customersCount,
                subtitle: 'Registered buyers'.tr,
                icon: Icons.people_alt_rounded,
                accentColor: AppColors.accentViolet,
                gradient: const [Color(0xFF1B172E), Color(0xFF120F20)],
              ),
            ),

            // Admins Card
            SizedBox(
              width: cardWidth,
              child: _StakeholderCard(
                title: 'Admins & Staff'.tr,
                count: metrics.totalAdmin,
                subtitle: 'System controllers'.tr,
                icon: Icons.admin_panel_settings_rounded,
                accentColor: AppColors.golden,
                gradient: const [Color(0xFF261E0E), Color(0xFF181308)],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StakeholderCard extends StatelessWidget {
  const _StakeholderCard({
    required this.title,
    required this.count,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.gradient,
    this.onTap,
  });

  final String title;
  final int count;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final List<Color> gradient;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.22),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.06),
            blurRadius: 14,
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
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, size: 19, color: accentColor),
                    ),
                    if (onTap != null)
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 15,
                        color: accentColor.withValues(alpha: 0.8),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  _formatNumber(count),
                  style: TextStyle(
                    color: AppColors.homeTextColor1,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: TextStyle(
                    color: AppColors.homeTextColor2,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: AppColors.homeTextColor3,
                    fontSize: 10.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
// 6. Commerce & Inventory Engine
// ---------------------------------------------------------------------------
class _CommerceEngineGrid extends StatelessWidget {
  const _CommerceEngineGrid({
    required this.metrics,
    required this.onNavigateTab,
  });

  final DashboardAdmin metrics;
  final void Function(int) onNavigateTab;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Catalog Products
        Expanded(
          child: _CommerceTile(
            label: 'Catalog SKUs'.tr,
            value: _formatNumber(metrics.productsCount),
            subtitle: 'Live items'.tr,
            icon: Icons.inventory_2_rounded,
            accentColor: const Color(0xFFFB923C),
          ),
        ),
        const SizedBox(width: 8),

        // Active Carts
        Expanded(
          child: _CommerceTile(
            label: 'Active Carts'.tr,
            value: _formatNumber(metrics.activeCarts),
            subtitle: 'In-session'.tr,
            icon: Icons.shopping_cart_checkout_rounded,
            accentColor: const Color(0xFF06B6D4),
          ),
        ),
        const SizedBox(width: 8),

        // Total Orders Count
        Expanded(
          child: _CommerceTile(
            label: 'Total Orders'.tr,
            value: _formatNumber(metrics.ordersCount),
            subtitle: 'Processed'.tr,
            icon: Icons.receipt_rounded,
            accentColor: AppColors.accentViolet,
            onTap: () => onNavigateTab(2),
          ),
        ),
      ],
    );
  }
}

class _CommerceTile extends StatelessWidget {
  const _CommerceTile({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    this.onTap,
  });

  final String label;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF101725),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withValues(alpha: 0.2)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: accentColor),
              const SizedBox(height: 10),
              Text(
                value,
                style: TextStyle(
                  color: AppColors.homeTextColor1,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: AppColors.homeTextColor2,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                subtitle,
                style: TextStyle(color: AppColors.homeTextColor3, fontSize: 10),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 7. Orders Fulfillment & Lifecycle Card
// ---------------------------------------------------------------------------
class _OrdersHealthCard extends StatelessWidget {
  const _OrdersHealthCard({required this.orders});

  final DashboardOrdersAdmin orders;

  @override
  Widget build(BuildContext context) {
    final gross = orders.totalGross > 0 ? orders.totalGross : 1;
    final netRate = (orders.totalNet / gross * 100).clamp(0.0, 100.0);
    final returnRate = (orders.returnedCount / gross * 100).clamp(0.0, 100.0);
    final cancelRate = (orders.cancelledCount / gross * 100).clamp(0.0, 100.0);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF101725),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 4 Key Order Stats Row
          Row(
            children: [
              Expanded(
                child: _OrderStatusBlock(
                  label: 'Gross Placed'.tr,
                  count: orders.totalGross,
                  accentColor: AppColors.accentBlue,
                  icon: Icons.all_inbox_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _OrderStatusBlock(
                  label: 'Net Completed'.tr,
                  count: orders.totalNet,
                  accentColor: AppColors.greenTextColor,
                  icon: Icons.verified_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _OrderStatusBlock(
                  label: 'Cancelled'.tr,
                  count: orders.cancelledCount,
                  accentColor: AppColors.redTextColor,
                  icon: Icons.cancel_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _OrderStatusBlock(
                  label: 'Returned'.tr,
                  count: orders.returnedCount,
                  accentColor: AppColors.golden,
                  icon: Icons.assignment_return_rounded,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Fulfillment Rate Bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Fulfillment Efficiency'.tr,
                    style: TextStyle(
                      color: AppColors.homeTextColor2,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${netRate.toStringAsFixed(1)}% success rate',
                    style: TextStyle(
                      color: AppColors.greenTextColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  height: 10,
                  child: Row(
                    children: [
                      // Net Portion
                      Expanded(
                        flex: (netRate * 10).toInt().clamp(1, 1000),
                        child: Container(color: AppColors.greenTextColor),
                      ),
                      // Cancelled Portion
                      Expanded(
                        flex: (cancelRate * 10).toInt().clamp(0, 1000),
                        child: Container(color: AppColors.redTextColor),
                      ),
                      // Returned Portion
                      Expanded(
                        flex: (returnRate * 10).toInt().clamp(0, 1000),
                        child: Container(color: AppColors.golden),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Top Status Breakdown List (if available)
          if (orders.statusBreakdown.isNotEmpty) ...[
            const SizedBox(height: 16),
            Divider(color: Colors.white.withValues(alpha: 0.06)),
            const SizedBox(height: 10),
            Text(
              'Pipeline Distribution'.tr,
              style: TextStyle(
                color: AppColors.homeTextColor3,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            for (final status in orders.statusBreakdown.take(4))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.accentViolet,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        status.name,
                        style: TextStyle(
                          color: AppColors.homeTextColor2,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      '${status.count}',
                      style: TextStyle(
                        color: AppColors.homeTextColor1,
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${status.percentOfTotal.toStringAsFixed(1)}%',
                        style: TextStyle(
                          color: AppColors.homeTextColor3,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _OrderStatusBlock extends StatelessWidget {
  const _OrderStatusBlock({
    required this.label,
    required this.count,
    required this.accentColor,
    required this.icon,
  });

  final String label;
  final int count;
  final Color accentColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0C131D),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accentColor.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: accentColor),
          const SizedBox(height: 6),
          Text(
            _formatNumber(count),
            style: TextStyle(
              color: AppColors.homeTextColor1,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(color: AppColors.homeTextColor3, fontSize: 10),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 8. Growth & Momentum Analytics Card
// ---------------------------------------------------------------------------
class _GrowthAnalyticsCard extends StatelessWidget {
  const _GrowthAnalyticsCard({
    required this.growth,
    required this.showWeek,
    required this.onTogglePeriod,
  });

  final DashboardGrowthAdmin growth;
  final bool showWeek;
  final ValueChanged<bool> onTogglePeriod;

  @override
  Widget build(BuildContext context) {
    final activeGrowth = showWeek ? growth.week : growth.month;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF101725),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Period Switcher Tab
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Comparative Momentum'.tr,
                style: TextStyle(
                  color: AppColors.homeTextColor1,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF0C131D),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                ),
                child: Row(
                  children: [
                    _ToggleTabButton(
                      label: 'Week'.tr,
                      isSelected: showWeek,
                      onTap: () => onTogglePeriod(true),
                    ),
                    _ToggleTabButton(
                      label: 'Month'.tr,
                      isSelected: !showWeek,
                      onTap: () => onTogglePeriod(false),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          if (activeGrowth != null) ...[
            Row(
              children: [
                // Revenue Expansion Tile
                Expanded(
                  child: _GrowthTile(
                    title: 'Revenue Growth'.tr,
                    percent: activeGrowth.sellGrowthPercent,
                    currentVal: _formatMoney(activeGrowth.currentSell),
                    previousVal: _formatMoney(activeGrowth.previousSell),
                    accentColor: AppColors.primaryColor,
                  ),
                ),
                const SizedBox(width: 10),
                // Orders Expansion Tile
                Expanded(
                  child: _GrowthTile(
                    title: 'Orders Growth'.tr,
                    percent: activeGrowth.ordersGrowthPercent,
                    currentVal: '${activeGrowth.currentOrders} orders',
                    previousVal: '${activeGrowth.previousOrders} prev',
                    accentColor: AppColors.accentViolet,
                  ),
                ),
              ],
            ),

            if (activeGrowth.note != null && activeGrowth.note!.isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.primaryColor.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.lightbulb_outline_rounded,
                      size: 15,
                      color: AppColors.primaryLightColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        activeGrowth.note!,
                        style: TextStyle(
                          color: AppColors.homeTextColor2,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ] else ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: Text(
                  'No growth data for this period.'.tr,
                  style: TextStyle(color: AppColors.homeTextColor3),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ToggleTabButton extends StatelessWidget {
  const _ToggleTabButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryColor.withValues(alpha: 0.18)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? AppColors.primaryLightColor
                : AppColors.homeTextColor3,
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _GrowthTile extends StatelessWidget {
  const _GrowthTile({
    required this.title,
    required this.percent,
    required this.currentVal,
    required this.previousVal,
    required this.accentColor,
  });

  final String title;
  final double percent;
  final String currentVal;
  final String previousVal;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final isPositive = percent >= 0;
    final color = isPositive
        ? AppColors.greenTextColor
        : AppColors.redTextColor;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF0C131D),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: AppColors.homeTextColor3,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isPositive
                    ? Icons.arrow_upward_rounded
                    : Icons.arrow_downward_rounded,
                size: 13,
                color: color,
              ),
              Text(
                '${isPositive ? '+' : ''}${percent.toStringAsFixed(1)}%',
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            currentVal,
            style: TextStyle(
              color: AppColors.homeTextColor1,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            'Prev: $previousVal',
            style: TextStyle(color: AppColors.homeTextColor3, fontSize: 10.5),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Section Header Helper
// ---------------------------------------------------------------------------
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 16, color: accentColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: AppColors.homeTextColor1,
                  fontSize: 14.5,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.2,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(color: AppColors.homeTextColor3, fontSize: 11),
              ),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class _HeaderActionLink extends StatelessWidget {
  const _HeaderActionLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.primaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AppColors.primaryColor.withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: AppColors.primaryLightColor,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 3),
            Icon(
              Icons.arrow_forward_rounded,
              size: 12,
              color: AppColors.primaryLightColor,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shimmer Skeleton Loading View
// ---------------------------------------------------------------------------
class _HomeAdminSkeleton extends StatelessWidget {
  const _HomeAdminSkeleton();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF101725),
      highlightColor: const Color(0xFF1B283D),
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          // Header skeleton
          Container(
            height: 70,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          const SizedBox(height: 16),
          // Nav ribbon skeleton
          Row(
            children: [
              for (int i = 0; i < 4; i++)
                Expanded(
                  child: Container(
                    height: 36,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          // Hero revenue card skeleton
          Container(
            height: 190,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          const SizedBox(height: 24),
          // Bar trend skeleton
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
            ),
          ),
          const SizedBox(height: 24),
          // 4 Grid cards skeleton
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Error & Retry State
// ---------------------------------------------------------------------------
class _DashboardError extends StatelessWidget {
  const _DashboardError({required this.message, required this.onRetry});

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
                'Dashboard Unavailable'.tr,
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
// Helpers & Grid Background Painter
// ---------------------------------------------------------------------------
String _formatMoney(num value) {
  final parts = value.toStringAsFixed(2).split('.');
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
