import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/Color.dart';
import '../../../common/custom_widget/logout_button.dart';
import '../../admin_panel/activity_report_admin/view/activity_report_view.dart';
import '../../admin_panel/app_version_admin/view/app_version_admin_view.dart';
import '../../admin_panel/dropshipper_admin/view/dropshipper_admin_view.dart';
import '../../admin_panel/home_admin/view/home_admin_view.dart';
import '../../admin_panel/lead_admin/view/ecommerce_lead_admin_view.dart';
import '../../admin_panel/lead_admin/view/lead_admin_view.dart';
import '../../admin_panel/order_admin/view/order_admin_view.dart';
import '../../admin_panel/potential_dropshippers_admin/view/potential_dropshippers_view.dart';
import '../../admin_panel/profile_admin/view/profile_admin_view.dart';
import '../../admin_panel/login_help_admin/view/support_desk_admin_view.dart';
import '../../admin_panel/wa_template_admin/view/wa_template_admin_view.dart';
import '../controller/root_controller.dart';

class RootAdminView extends GetView<RootController> {
  const RootAdminView({super.key});

  @override
  Widget build(BuildContext context) {
    final tabs = [
      _AdminTab(
        'Home'.tr,
        Icons.space_dashboard_rounded,
        AppColors.primaryColor,
      ),
      _AdminTab(
        'Dropshippers'.tr,
        Icons.local_shipping_rounded,
        AppColors.greenTextColor,
      ),
      _AdminTab(
        'Orders'.tr,
        Icons.receipt_long_rounded,
        AppColors.accentViolet,
      ),
      _AdminTab('Vendors'.tr, Icons.storefront_rounded, AppColors.accentBlue),
      _AdminTab('Profile'.tr, Icons.person_rounded, AppColors.golden),
    ];

    return Obx(() {
      final selectedIndex = controller.adminTabIndex.value;
      final drawerPage = controller.selectedDrawerPage.value;
      final activeColor = drawerPage != null
          ? _drawerAccentColor(drawerPage)
          : tabs[selectedIndex].color;

      return Scaffold(
        backgroundColor: AppColors.backgroundColor,
        drawer: _AdminDrawer(controller: controller),
        appBar: AppBar(
          backgroundColor: AppColors.backgroundColor,
          elevation: 0,
          scrolledUnderElevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
          titleSpacing: 0,
          title: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: activeColor,
                  boxShadow: [
                    BoxShadow(
                      color: activeColor.withValues(alpha: 0.6),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    drawerPage?.tr ?? tabs[selectedIndex].label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16.5,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.2,
                    ),
                  ),
                  Text(
                    drawerPage != null ? 'ADMIN MODULE' : 'CORE WORKSPACE',
                    style: TextStyle(
                      color: AppColors.homeTextColor3,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            if (drawerPage != null)
              IconButton(
                tooltip: 'Back to Dashboard'.tr,
                icon: Icon(
                  Icons.close_rounded,
                  color: AppColors.homeTextColor2,
                ),
                onPressed: controller.returnToDashboard,
              ),
            LogoutIconButton(color: AppColors.homeTextColor2),
          ],
        ),
        body: drawerPage == _appUpdatesPage
            ? const AppVersionAdminView()
            : drawerPage == _leadManagerPage
            ? const LeadAdminView()
            : drawerPage == _ecommerceLeadsPage
            ? const EcommerceLeadAdminView()
            : drawerPage == _potentialPage
            ? const PotentialDropshippersView()
            : drawerPage == _activityReportPage
            ? const ActivityReportView()
            : drawerPage == _waTemplatesPage
            ? const WaTemplateAdminView()
            : drawerPage == 'Support Ticket'
            ? const SupportDeskAdminView()
            : drawerPage != null
            ? _DrawerPagePlaceholder(
                label: drawerPage,
                icon: _drawerIcon(drawerPage),
                accentColor: _drawerAccentColor(drawerPage),
                onReturnHome: controller.returnToDashboard,
              )
            : selectedIndex == 0
            ? const HomeAdminView()
            : selectedIndex == 1
            ? const DropshipperAdminView()
            : selectedIndex == 2
            ? const OrderAdminView()
            : selectedIndex == 4
            ? const ProfileAdminView()
            : _AdminTabPlaceholder(
                label: tabs[selectedIndex].label,
                icon: tabs[selectedIndex].icon,
                color: tabs[selectedIndex].color,
              ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
            ),
          ),
          child: BottomNavigationBar(
            currentIndex: selectedIndex,
            onTap: controller.selectAdminTab,
            type: BottomNavigationBarType.fixed,
            backgroundColor: AppColors.surfaceColor,
            selectedItemColor: AppColors.primaryColor,
            unselectedItemColor: AppColors.homeTextColor3,
            selectedFontSize: 11,
            unselectedFontSize: 11,
            items: [
              for (final tab in tabs)
                BottomNavigationBarItem(icon: Icon(tab.icon), label: tab.label),
            ],
          ),
        ),
      );
    });
  }
}

// ---------------------------------------------------------------------------
// High-tech Cyber Dark Admin Drawer
// ---------------------------------------------------------------------------
class _AdminDrawer extends StatelessWidget {
  const _AdminDrawer({required this.controller});

  final RootController controller;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.backgroundColor,
      surfaceTintColor: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.backgroundColor,
          border: Border(
            right: BorderSide(
              color: Colors.white.withValues(alpha: 0.06),
              width: 1,
            ),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // 1. Premium Cyber Header
              _DrawerHeroHeader(controller: controller),

              // 2. Scrollable Navigation Sections
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 20),
                  children: [
                    // A. Quick Workspaces Hub (Core Tabs)
                    _SectionTitle(
                      title: 'CORE PLATFORM'.tr,
                      badge: 'WORKSPACES'.tr,
                      badgeColor: AppColors.primaryColor,
                    ),
                    const SizedBox(height: 8),
                    _QuickWorkspacesRibbon(controller: controller),

                    const SizedBox(height: 20),

                    // B. Financial Suite (Interactive Accounts)
                    _SectionTitle(
                      title: 'FINANCIAL SUITE'.tr,
                      badge: 'LIVE LEDGER'.tr,
                      badgeColor: AppColors.greenTextColor,
                    ),
                    const SizedBox(height: 8),
                    _FinancialSuiteGroup(controller: controller),

                    const SizedBox(height: 20),

                    // Reports (web: Reports and Analytics)
                    _SectionTitle(
                      title: 'REPORTS & ANALYTICS'.tr,
                      badge: 'LIVE'.tr,
                      badgeColor: AppColors.accentBlue,
                    ),
                    const SizedBox(height: 8),
                    _SmartDrawerTile(
                      label: _activityReportPage,
                      subtitle: 'Who did what, by day, week, month'.tr,
                      icon: Icons.insights_rounded,
                      accentColor: AppColors.accentBlue,
                      tag: 'REPORT'.tr,
                      controller: controller,
                    ),

                    const SizedBox(height: 20),

                    // C. Operations & Teammates
                    _SectionTitle(
                      title: 'OPERATIONS & NETWORK'.tr,
                      badge: 'ACTIVE'.tr,
                      badgeColor: AppColors.accentBlue,
                    ),
                    const SizedBox(height: 8),
                    _SmartDrawerTile(
                      label: 'Support Ticket',
                      subtitle: 'Support tickets & login help'.tr,
                      icon: Icons.support_agent_rounded,
                      accentColor: AppColors.golden,
                      tag: 'HELP DESK'.tr,
                      controller: controller,
                    ),
                    const SizedBox(height: 8),
                    _SmartDrawerTile(
                      label: _potentialPage,
                      subtitle: 'Invite to a campaign or marketing'.tr,
                      icon: Icons.trending_up_rounded,
                      accentColor: AppColors.greenTextColor,
                      tag: 'GROWTH'.tr,
                      controller: controller,
                    ),
                    const SizedBox(height: 8),
                    _SmartDrawerTile(
                      label: 'Marketer',
                      subtitle: 'Affiliate tracking & campaigns'.tr,
                      icon: Icons.campaign_rounded,
                      accentColor: AppColors.accentCoral,
                      tag: 'GROWTH'.tr,
                      controller: controller,
                    ),
                    const SizedBox(height: 8),
                    _SmartDrawerTile(
                      label: 'Teammate',
                      subtitle: 'Staff members & permission roles'.tr,
                      icon: Icons.groups_rounded,
                      accentColor: AppColors.accentBlue,
                      tag: 'ACCESS'.tr,
                      controller: controller,
                    ),

                    const SizedBox(height: 20),

                    // D. Leads (web: লিড (Lead) → Lead Manager, ইকমার্স লিড)
                    _SectionTitle(
                      title: 'LEADS'.tr,
                      badge: 'CRM'.tr,
                      badgeColor: AppColors.accentViolet,
                    ),
                    const SizedBox(height: 8),
                    _SmartDrawerTile(
                      label: _leadManagerPage,
                      subtitle: 'Prospects, calls & follow-ups'.tr,
                      icon: Icons.person_search_rounded,
                      accentColor: AppColors.accentViolet,
                      tag: 'CRM'.tr,
                      controller: controller,
                    ),
                    const SizedBox(height: 8),
                    _SmartDrawerTile(
                      label: _ecommerceLeadsPage,
                      subtitle: 'Ecommerce website requests'.tr,
                      icon: Icons.public_rounded,
                      accentColor: AppColors.accentBlue,
                      tag: 'WEB'.tr,
                      controller: controller,
                    ),
                    const SizedBox(height: 8),
                    _SmartDrawerTile(
                      label: _waTemplatesPage,
                      subtitle: 'Message templates, same as the web'.tr,
                      icon: Icons.chat_rounded,
                      accentColor: AppColors.greenTextColor,
                      tag: 'WA'.tr,
                      controller: controller,
                    ),

                    const SizedBox(height: 20),

                    // E. System
                    _SectionTitle(
                      title: 'SYSTEM'.tr,
                      badge: 'CONFIG'.tr,
                      badgeColor: AppColors.primaryColor,
                    ),
                    const SizedBox(height: 8),
                    _SmartDrawerTile(
                      label: _appUpdatesPage,
                      subtitle: 'Mobile app releases & forced updates'.tr,
                      icon: Icons.system_update_rounded,
                      accentColor: AppColors.primaryColor,
                      tag: 'RELEASES'.tr,
                      controller: controller,
                    ),
                  ],
                ),
              ),

              // 3. Bottom Diagnostics & Actions Footer
              _DrawerFooter(controller: controller),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Drawer Header (Cyber Gradient & Identity)
// ---------------------------------------------------------------------------
class _DrawerHeroHeader extends StatelessWidget {
  const _DrawerHeroHeader({required this.controller});

  final RootController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 16, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF131D31), Color(0xFF0C131E)],
        ),
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.07)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: Status pill + Close button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.greenTextColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.greenTextColor.withValues(alpha: 0.3),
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
                              alpha: 0.6,
                            ),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'SYSTEM OPERATIONAL'.tr,
                      style: TextStyle(
                        color: AppColors.greenTextColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                icon: Icon(
                  Icons.close_rounded,
                  color: AppColors.homeTextColor3,
                  size: 20,
                ),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Brand row: Shield logo squircle + Title
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13),
                  gradient: LinearGradient(
                    colors: [AppColors.primaryColor, AppColors.accentViolet],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryColor.withValues(alpha: 0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    Icons.admin_panel_settings_rounded,
                    color: AppColors.textColorBlack,
                    size: 26,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dropship Control'.tr,
                      style: TextStyle(
                        color: AppColors.homeTextColor1,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Admin Command Suite'.tr,
                      style: TextStyle(
                        color: AppColors.homeTextColor3,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Admin Profile Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF101826),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
            ),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primaryColor.withValues(alpha: 0.15),
                  ),
                  child: Icon(
                    Icons.shield_outlined,
                    size: 14,
                    color: AppColors.primaryColor,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Root Administrator'.tr,
                    style: TextStyle(
                      color: AppColors.homeTextColor2,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentViolet.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: AppColors.accentViolet.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    'SUPER ADMIN'.tr,
                    style: TextStyle(
                      color: AppColors.accentViolet,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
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

// ---------------------------------------------------------------------------
// Section Title with Badge
// ---------------------------------------------------------------------------
class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    required this.badge,
    required this.badgeColor,
  });

  final String title;
  final String badge;
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            color: AppColors.homeTextColor3,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: badgeColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            badge,
            style: TextStyle(
              color: badgeColor,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Quick Workspaces Hub (Core Admin Tabs)
// ---------------------------------------------------------------------------
class _QuickWorkspacesRibbon extends StatelessWidget {
  const _QuickWorkspacesRibbon({required this.controller});

  final RootController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final selectedTab = controller.adminTabIndex.value;
      final isDrawerPageActive = controller.selectedDrawerPage.value != null;

      final items = [
        (0, 'Home'.tr, Icons.space_dashboard_rounded, AppColors.primaryColor),
        (
          1,
          'Dropshippers'.tr,
          Icons.local_shipping_rounded,
          AppColors.greenTextColor,
        ),
        (2, 'Orders'.tr, Icons.receipt_long_rounded, AppColors.accentViolet),
        (3, 'Vendors'.tr, Icons.storefront_rounded, AppColors.accentBlue),
        (4, 'Profile'.tr, Icons.person_rounded, AppColors.golden),
      ];

      return Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF101725),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final (idx, label, icon, color) in items)
              _WorkspaceChip(
                label: label,
                icon: icon,
                color: color,
                isSelected: !isDrawerPageActive && selectedTab == idx,
                onTap: () {
                  controller.selectAdminTab(idx);
                  Navigator.of(context).pop();
                },
              ),
          ],
        ),
      );
    });
  }
}

class _WorkspaceChip extends StatelessWidget {
  const _WorkspaceChip({
    required this.label,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: isSelected
                ? color.withValues(alpha: 0.18)
                : const Color(0xFF0C131D),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected
                  ? color.withValues(alpha: 0.5)
                  : Colors.white.withValues(alpha: 0.05),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 15,
                color: isSelected ? color : AppColors.homeTextColor3,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.homeTextColor2,
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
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
// Financial Suite Group (Accounts, Cashflow & Transactions)
// ---------------------------------------------------------------------------
class _FinancialSuiteGroup extends StatelessWidget {
  const _FinancialSuiteGroup({required this.controller});

  final RootController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isExpanded = controller.isAccountsExpanded.value;
      final selectedPage = controller.selectedDrawerPage.value;
      final hasSelectedChild =
          selectedPage == 'Cashflow reports' || selectedPage == 'Transactions';

      return Container(
        decoration: BoxDecoration(
          color: const Color(0xFF101725),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: hasSelectedChild
                ? AppColors.greenTextColor.withValues(alpha: 0.35)
                : Colors.white.withValues(alpha: 0.06),
          ),
        ),
        child: Column(
          children: [
            // Header Accordion Tile
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: controller.toggleAccountsExpanded,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: AppColors.greenTextColor.withValues(
                            alpha: 0.15,
                          ),
                        ),
                        child: Icon(
                          Icons.account_balance_wallet_rounded,
                          color: AppColors.greenTextColor,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Accounts & Treasury'.tr,
                              style: TextStyle(
                                color: AppColors.homeTextColor1,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Ledger, payouts & flow records'.tr,
                              style: TextStyle(
                                color: AppColors.homeTextColor3,
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        isExpanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: AppColors.homeTextColor3,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            if (isExpanded) ...[
              Divider(height: 1, color: Colors.white.withValues(alpha: 0.05)),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    _SmartDrawerTile(
                      label: 'Cashflow reports',
                      subtitle: 'Inflow, outflow & margin health'.tr,
                      icon: Icons.query_stats_rounded,
                      accentColor: AppColors.greenTextColor,
                      tag: 'AUDIT'.tr,
                      controller: controller,
                      isNested: true,
                    ),
                    const SizedBox(height: 6),
                    _SmartDrawerTile(
                      label: 'Transactions',
                      subtitle: 'Settlements & gateway logs'.tr,
                      icon: Icons.swap_horiz_rounded,
                      accentColor: AppColors.accentViolet,
                      tag: 'LEDGER'.tr,
                      controller: controller,
                      isNested: true,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    });
  }
}

// ---------------------------------------------------------------------------
// Smart Animated Navigation Tile
// ---------------------------------------------------------------------------
class _SmartDrawerTile extends StatelessWidget {
  const _SmartDrawerTile({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.tag,
    required this.controller,
    this.isNested = false,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final String tag;
  final RootController controller;
  final bool isNested;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSelected = controller.selectedDrawerPage.value == label;

      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            controller.selectDrawerPage(label);
            Navigator.of(context).pop();
          },
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: EdgeInsets.symmetric(
              horizontal: 12,
              vertical: isNested ? 9 : 11,
            ),
            decoration: BoxDecoration(
              gradient: isSelected
                  ? LinearGradient(
                      colors: [
                        accentColor.withValues(alpha: 0.18),
                        accentColor.withValues(alpha: 0.06),
                      ],
                    )
                  : null,
              color: isSelected
                  ? null
                  : (isNested
                        ? const Color(0xFF0C131D)
                        : const Color(0xFF101725)),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected
                    ? accentColor.withValues(alpha: 0.5)
                    : Colors.white.withValues(alpha: 0.05),
                width: isSelected ? 1.2 : 1,
              ),
            ),
            child: Row(
              children: [
                // Icon squircle
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: isSelected
                        ? accentColor.withValues(alpha: 0.25)
                        : accentColor.withValues(alpha: 0.12),
                  ),
                  child: Icon(icon, size: 19, color: accentColor),
                ),
                const SizedBox(width: 12),
                // Text
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label.tr,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : AppColors.homeTextColor1,
                          fontSize: 13,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: isSelected
                              ? accentColor.withValues(alpha: 0.85)
                              : AppColors.homeTextColor3,
                          fontSize: 10.5,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Tag badge or active indicator
                if (isSelected)
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accentColor,
                      boxShadow: [
                        BoxShadow(
                          color: accentColor.withValues(alpha: 0.8),
                          blurRadius: 5,
                        ),
                      ],
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      tag,
                      style: TextStyle(
                        color: accentColor,
                        fontSize: 8.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

// ---------------------------------------------------------------------------
// Drawer Footer (Diagnostics & Quick Dashboard Return)
// ---------------------------------------------------------------------------
class _DrawerFooter extends StatelessWidget {
  const _DrawerFooter({required this.controller});

  final RootController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0F18),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
        ),
      ),
      child: Column(
        children: [
          Obx(() {
            final isDrawerPageActive =
                controller.selectedDrawerPage.value != null;
            if (!isDrawerPageActive) return const SizedBox.shrink();

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    controller.returnToDashboard();
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.dashboard_rounded, size: 16),
                  label: Text('Return to Dashboard'.tr),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    foregroundColor: AppColors.textColorBlack,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            );
          }),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  confirmLogout();
                },
                icon: const Icon(Icons.logout_rounded, size: 16),
                label: Text('Log out'.tr),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFFF6B6B),
                  side: BorderSide(
                    color: const Color(0xFFFF6B6B).withValues(alpha: 0.45),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dropship Core Engine'.tr,
                    style: TextStyle(
                      color: AppColors.homeTextColor2,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'App Version'.tr,
                    style: TextStyle(
                      color: AppColors.homeTextColor3,
                      fontSize: 9.5,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF131D2E),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                ),
                child: Text(
                  'v1.0.0',
                  style: TextStyle(
                    color: AppColors.primaryColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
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
// Supporting Tab & Placeholder Classes
// ---------------------------------------------------------------------------
class _AdminTab {
  const _AdminTab(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

class _AdminTabPlaceholder extends StatelessWidget {
  const _AdminTabPlaceholder({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.backgroundColor,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: color.withValues(alpha: 0.15),
                border: Border.all(color: color.withValues(alpha: 0.3)),
              ),
              child: Center(child: Icon(icon, size: 36, color: color)),
            ),
            const SizedBox(height: 16),
            Text(
              label,
              style: TextStyle(
                color: AppColors.homeTextColor1,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Under active development'.tr,
              style: TextStyle(color: AppColors.homeTextColor3, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerPagePlaceholder extends StatelessWidget {
  const _DrawerPagePlaceholder({
    required this.label,
    required this.icon,
    required this.accentColor,
    required this.onReturnHome,
  });

  final String label;
  final IconData icon;
  final Color accentColor;
  final VoidCallback onReturnHome;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.backgroundColor,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Hero Glowing Squircle
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      accentColor.withValues(alpha: 0.3),
                      accentColor.withValues(alpha: 0.1),
                    ],
                  ),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.4),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: accentColor.withValues(alpha: 0.25),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Center(child: Icon(icon, size: 38, color: accentColor)),
              ),

              const SizedBox(height: 20),

              // Title
              Text(
                label.tr,
                style: TextStyle(
                  color: AppColors.homeTextColor1,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.3,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                'Standalone Administrative Management Module'.tr,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.homeTextColor3, fontSize: 13),
              ),

              const SizedBox(height: 20),

              // Status Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF101725),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.greenTextColor,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.greenTextColor.withValues(
                                  alpha: 0.6,
                                ),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'DATA STREAM: ACTIVE'.tr,
                          style: TextStyle(
                            color: AppColors.greenTextColor,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.6,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'HTTP 200 OK',
                          style: TextStyle(
                            color: AppColors.homeTextColor3,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Divider(
                      height: 1,
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Live synchronized with backend cloud services. Real-time updates and logs are actively processed.'
                          .tr,
                      textAlign: TextAlign.start,
                      style: TextStyle(
                        color: AppColors.homeTextColor2,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Return Home Button
              FilledButton.icon(
                onPressed: onReturnHome,
                icon: const Icon(Icons.arrow_back_rounded, size: 16),
                label: Text('Back to Main Dashboard'.tr),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: AppColors.textColorBlack,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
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
// Helpers for Icon and Accent Color Lookup
// ---------------------------------------------------------------------------
IconData _drawerIcon(String label) {
  return switch (label) {
    'Cashflow reports' => Icons.query_stats_rounded,
    'Transactions' => Icons.swap_horiz_rounded,
    'Support Ticket' => Icons.support_agent_rounded,
    'Marketer' => Icons.campaign_rounded,
    'Teammate' => Icons.groups_rounded,
    _appUpdatesPage => Icons.system_update_rounded,
    _leadManagerPage => Icons.person_search_rounded,
    _ecommerceLeadsPage => Icons.public_rounded,
    _waTemplatesPage => Icons.chat_rounded,
    _potentialPage => Icons.trending_up_rounded,
    _activityReportPage => Icons.insights_rounded,
    _ => Icons.widgets_outlined,
  };
}

const _appUpdatesPage = 'App Updates';
const _leadManagerPage = 'Lead Manager';
const _ecommerceLeadsPage = 'Ecommerce Leads';
const _waTemplatesPage = 'WhatsApp Templates';
const _potentialPage = 'Potential Dropshippers';
const _activityReportPage = 'Activity Report';

Color _drawerAccentColor(String label) {
  return switch (label) {
    'Cashflow reports' => AppColors.greenTextColor,
    'Transactions' => AppColors.accentViolet,
    'Support Ticket' => AppColors.golden,
    'Marketer' => AppColors.accentCoral,
    'Teammate' => AppColors.accentBlue,
    _waTemplatesPage => AppColors.greenTextColor,
    _potentialPage => AppColors.greenTextColor,
    _activityReportPage => AppColors.accentBlue,
    _ => AppColors.primaryColor,
  };
}
