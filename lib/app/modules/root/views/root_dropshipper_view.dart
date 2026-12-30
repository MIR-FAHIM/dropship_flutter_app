import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../common/Color.dart';
import '../../dropshipper_panel/checkout_dropshipper/view/cart_view.dart';
import '../../dropshipper_panel/checkout_dropshipper/view/checkout_view.dart';
import '../../dropshipper_panel/checkout_dropshipper/view/quick_order_view.dart';
import '../../dropshipper_panel/claude_dropshipper/view/claude_view.dart';
import '../../dropshipper_panel/content_dropshipper/view/content_view.dart';
import '../../dropshipper_panel/experts_dropshipper/view/hire_details_view.dart';
import '../../dropshipper_panel/experts_dropshipper/view/hire_experts_view.dart';
import '../../dropshipper_panel/experts_dropshipper/view/my_hires_view.dart';
import '../../dropshipper_panel/facebook_dropshipper/view/facebook_pages_view.dart';
import '../../dropshipper_panel/help_dropshipper/view/faq_view.dart';
import '../../dropshipper_panel/help_dropshipper/view/guideline_view.dart';
import '../../dropshipper_panel/help_dropshipper/view/learning_video_view.dart';
import '../../dropshipper_panel/help_dropshipper/view/notices_view.dart';
import '../../dropshipper_panel/help_dropshipper/view/notifications_view.dart';
import '../../dropshipper_panel/help_dropshipper/view/support_view.dart';
import '../../dropshipper_panel/home_dropshipper/view/home_dropshipper_view.dart';
import '../../dropshipper_panel/money_dropshipper/view/payments_view.dart';
import '../../dropshipper_panel/money_dropshipper/view/payout_invoice_view.dart';
import '../../dropshipper_panel/money_dropshipper/view/payout_list_view.dart';
import '../../dropshipper_panel/money_dropshipper/view/sales_view.dart';
import '../../dropshipper_panel/money_dropshipper/view/withdraw_view.dart';
import '../../dropshipper_panel/my_store_dropshipper/view/my_store_view.dart';
import '../../dropshipper_panel/orders_dropshipper/view/order_details_view.dart';
import '../../dropshipper_panel/orders_dropshipper/view/order_list_view.dart';
import '../../dropshipper_panel/orders_dropshipper/view/order_tracking_view.dart';
import '../../dropshipper_panel/products_dropshipper/controller/product_list_controller.dart';
import '../../dropshipper_panel/products_dropshipper/view/categories_view.dart';
import '../../dropshipper_panel/products_dropshipper/view/favourites_view.dart';
import '../../dropshipper_panel/products_dropshipper/view/leaderboard_view.dart';
import '../../dropshipper_panel/products_dropshipper/view/product_details_view.dart';
import '../../dropshipper_panel/products_dropshipper/view/product_list_view.dart';
import '../../dropshipper_panel/profile_dropshipper/view/change_password_view.dart';
import '../../dropshipper_panel/profile_dropshipper/view/payment_accounts_view.dart';
import '../../dropshipper_panel/profile_dropshipper/view/profile_dropshipper_view.dart';
import '../../dropshipper_panel/profile_dropshipper/view/profile_forms_view.dart';
import '../../dropshipper_panel/partnership_dropshipper/view/partnership_view.dart';
import '../../dropshipper_panel/sourcing_dropshipper/view/sourcing_view.dart';
import '../../dropshipper_panel/stores_dropshipper/view/store_products_view.dart';
import '../../dropshipper_panel/stores_dropshipper/view/stores_view.dart';
import '../../dropshipper_panel/take_care_dropshipper/view/take_care_view.dart';
import '../../dropshipper_panel/team_dropshipper/view/my_team_view.dart';
import '../../dropshipper_panel/team_dropshipper/view/passive_income_view.dart';
import '../../dropshipper_panel/website_dropshipper/view/ecommerce_view.dart';
import '../../dropshipper_panel/website_dropshipper/view/website_view.dart';
import '../controller/root_dropshipper_controller.dart';
import '../model/dropshipper_menu.dart';
import 'widgets/dropshipper_drawer.dart';
import 'widgets/dropshipper_notifications_sheet.dart';
import 'widgets/dropshipper_page_soon.dart';

/// Dropshipper panel: bottom tabs, menu, top bar. A page that is ready is added
/// to [_page]; the others say they are coming and open on the website.
class RootDropshipperView extends GetView<RootDropshipperController> {
  const RootDropshipperView({super.key});

  Widget _page(String path) {
    final plain = path.split('?').first;
    for (final kind in ProductListKind.values) {
      if (kind.owns(plain)) {
        return ProductListView(kind, key: ValueKey(kind));
      }
    }
    if (RegExp(r'^/app/productdetails/\d+$').hasMatch(plain)) {
      if (path ==
          DropshipperPaths.quickOrder(int.parse(plain.split('/').last))) {
        return QuickOrderView(key: ValueKey(path));
      }
      return ProductDetailsView(key: ValueKey(plain));
    }
    if (DropshipperPaths.isOrder(plain)) {
      return OrderDetailsView(key: ValueKey(plain));
    }
    if (plain == DropshipperPaths.payoutInvoices) {
      return Uri.parse(path).queryParameters.containsKey('invoice')
          ? PayoutInvoiceView(key: ValueKey(path))
          : const PayoutListView();
    }
    if (plain == DropshipperPaths.myHires && path.contains('?open=')) {
      return const HireDetailsView();
    }
    if (plain == DropshipperPaths.partnership) return const PartnershipView();
    if (DropshipperPaths.storeIn(plain) != null) {
      return const StoreProductsView();
    }
    if (plain == DropshipperPaths.storeProfile) return const MyStoreView();
    if (plain == DropshipperPaths.facebookPages) {
      return const FacebookPagesView();
    }
    if (plain == DropshipperPaths.track) return const OrderTrackingView();
    return _fixedPage(path);
  }

  Widget _fixedPage(String path) => switch (path) {
    DropshipperPaths.orders => const OrderListView(),
    DropshipperPaths.withdraw => const WithdrawView(),
    DropshipperPaths.billing || '/app/billing' => const PaymentsView(),
    DropshipperPaths.salesAndProfit => const SalesView(),
    DropshipperPaths.myTeam => const MyTeamView(),
    DropshipperPaths.passiveIncome => const PassiveIncomeView(),
    DropshipperPaths.stores => const StoresView(),
    DropshipperPaths.myWebsite => const WebsiteView(),
    DropshipperPaths.ecommerce => const EcommerceView(),
    DropshipperPaths.claudeAi => const ClaudeView(),
    DropshipperPaths.sourcing => const SourcingView(),
    DropshipperPaths.content => const ContentView(),
    DropshipperPaths.hireExperts => const HireExpertsView(),
    DropshipperPaths.myHires => const MyHiresView(),
    DropshipperPaths.takeCare => const TakeCareView(),
    DropshipperPaths.notifications => const NotificationsView(),
    DropshipperPaths.notices => const NoticesView(),
    DropshipperPaths.support => const SupportView(),
    DropshipperPaths.guideline => const GuidelineView(),
    DropshipperPaths.learningVideo => const LearningVideoView(),
    DropshipperPaths.faq => const FaqView(),
    DropshipperPaths.cart => const CartView(),
    DropshipperPaths.checkout => const CheckoutView(
      key: ValueKey('checkout-cart'),
      quick: false,
    ),
    DropshipperPaths.quickCheckout => const CheckoutView(
      key: ValueKey('checkout-quick'),
      quick: true,
    ),
    DropshipperPaths.categories => const CategoriesView(),
    DropshipperPaths.favourites => const FavouritesView(),
    DropshipperPaths.leaderboard => const LeaderboardView(),
    DropshipperPaths.home => const HomeDropshipperView(),
    DropshipperPaths.account => const ProfileDropshipperView(),
    DropshipperPaths.profileInfo => const ProfileInfoView(),
    DropshipperPaths.profileContact => const ProfileContactView(),
    DropshipperPaths.profileWithdrawal ||
    DropshipperPaths.paymentAccounts => const PaymentAccountsView(),
    DropshipperPaths.changePassword => const ChangePasswordView(),
    _ => DropshipperPageSoon(key: ValueKey(path), path: path),
  };

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final path = controller.path.value;
      final tab = controller.tabIndex;
      final bangla = controller.inBangla.value;
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && !controller.goBack()) SystemNavigator.pop();
        },
        child: Scaffold(
          key: controller.scaffoldKey,
          backgroundColor: AppColors.backgroundColor,
          drawer: const DropshipperDrawer(),
          appBar: AppBar(
            backgroundColor: AppColors.backgroundColor,
            elevation: 0,
            scrolledUnderElevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            titleSpacing: 0,
            title: Text(
              path == DropshipperPaths.home
                  ? 'ResellerBrain'
                  : dropshipperPage(path).title(bangla),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            actions: [
              if (tab < 0)
                IconButton(
                  tooltip: 'Back',
                  onPressed: controller.goBack,
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
              _CountIcon(
                tooltip: 'Notifications',
                icon: Icons.notifications_none_rounded,
                count: controller.unreadCount.value,
                onTap: () => showDropshipperNotifications(context),
              ),
              _CountIcon(
                tooltip: 'Cart',
                icon: Icons.shopping_cart_outlined,
                count: controller.cartCount.value,
                onTap: controller.openCart,
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: Column(
            children: [
              const _BalanceStrip(),
              Expanded(child: _page(path)),
            ],
          ),
          bottomNavigationBar: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.dividerColor)),
            ),
            child: BottomNavigationBar(
              // A menu page has no tab of its own: show none as chosen.
              currentIndex: tab < 0 ? 0 : tab,
              onTap: (index) => controller.open(dropshipperTabs[index].path),
              type: BottomNavigationBarType.fixed,
              backgroundColor: const Color(0xFF0E1521),
              selectedItemColor: tab < 0
                  ? AppColors.homeTextColor3
                  : AppColors.primaryColor,
              unselectedItemColor: AppColors.homeTextColor3,
              selectedFontSize: 11.5,
              unselectedFontSize: 11.5,
              items: [
                for (final item in dropshipperTabs)
                  BottomNavigationBarItem(
                    icon: Icon(item.icon),
                    label: item.title(bangla),
                  ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

class _CountIcon extends StatelessWidget {
  const _CountIcon({
    required this.tooltip,
    required this.icon,
    required this.count,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onTap,
    icon: Badge(
      isLabelVisible: count > 0,
      label: Text(count > 99 ? '99+' : '$count'),
      backgroundColor: AppColors.redColor,
      textColor: Colors.white,
      child: Icon(icon),
    ),
  );
}

/// Hidden balance with a button to show it, and the language switch.
class _BalanceStrip extends GetView<RootDropshipperController> {
  const _BalanceStrip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 0, 10, 0),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1521),
        border: Border.symmetric(
          horizontal: BorderSide(color: AppColors.dividerColor),
        ),
      ),
      child: Obx(() {
        final shown = controller.showBalance.value;
        final amount = controller.balance.value;
        final bangla = controller.inBangla.value;
        return Row(
          children: [
            TextButton.icon(
              onPressed: () {
                controller.showBalance.toggle();
                if (controller.showBalance.value) controller.loadBalance();
              },
              icon: Icon(
                shown
                    ? Icons.visibility_off_outlined
                    : Icons.account_balance_wallet_outlined,
                size: 17,
              ),
              label: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * 0.3,
                ),
                child: Text(
                  shown ? 'Hide balance' : 'Balance',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primaryColor,
              ),
            ),
            Expanded(
              child: Text(
                !shown
                    ? '৳ ••••'
                    : amount != null
                    ? '৳${_amount(amount)}'
                    : controller.balanceLoading.value
                    ? 'Loading…'
                    : 'Could not load balance',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: shown && amount == null
                      ? AppColors.homeTextColor3
                      : AppColors.homeTextColor1,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            _LanguageButton(
              label: 'EN',
              chosen: !bangla,
              onTap: () => controller.setBangla(false),
            ),
            _LanguageButton(
              label: 'বাং',
              chosen: bangla,
              onTap: () => controller.setBangla(true),
            ),
          ],
        );
      }),
    );
  }

  /// 12345.5 → 12,345.5
  static String _amount(num value) {
    final parts = value.toStringAsFixed(2).split('.');
    final whole = parts[0].replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
      (m) => '${m[1]},',
    );
    final rest = parts[1].replaceFirst(RegExp(r'0+$'), '');
    return rest.isEmpty ? whole : '$whole.$rest';
  }
}

class _LanguageButton extends StatelessWidget {
  const _LanguageButton({
    required this.label,
    required this.chosen,
    required this.onTap,
  });

  final String label;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: chosen,
    button: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: chosen
              ? AppColors.primaryColor.withValues(alpha: 0.16)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: chosen ? AppColors.primaryColor : AppColors.homeTextColor3,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ),
  );
}
