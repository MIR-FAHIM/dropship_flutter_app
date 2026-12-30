import 'package:flutter/material.dart';

/// Website addresses of the dropshipper pages. The app uses the same paths, so
/// notification links and the activity report mean the same in both.
class DropshipperPaths {
  static const home = '/app/dashboard-new';
  static const products = '/app/all-product-category';
  static const orders = '/app/order';
  static const withdraw = '/app/withdraw';
  static const account = '/app/profile';
  static const profileInfo = '/app/profile?tab=info';
  static const profileContact = '/app/profile?tab=contact';
  static const profileWithdrawal = '/app/profile?tab=withdrawal';
  static const paymentAccounts = '/app/add-payment-account';
  static const changePassword = '/app/change-password';

  static const hireExperts = '/app/hire-experts';
  static const myHires = '/app/my-hires';
  static const partnership = '/app/marketer-partnership';

  /// A request to an expert.
  static String hire(int id) => '$myHires?open=$id';

  static const takeCare = '/app/take-care';
  static const weeklyTop = '/app/weekly-top-products';
  static const leaderboard = '/app/product-leaderboard';
  static const stores = '/app/all-store';
  static const sourcing = '/app/sourcing-request';
  static const content = '/app/post';
  static const salesAndProfit = '/app/saleandprofit';
  static const billing = '/app/billing/payments';
  static const myTeam = '/app/my-team';
  static const passiveIncome = '/app/passive-income';
  static const guideline = '/app/sale-guide-line';
  static const learningVideo = '/app/learning-video';
  static const faq = '/app/faq';
  static const storeProfile = '/app/store-profile';
  static const facebookPages = '/app/facebook-pages';
  static const claudeAi = '/app/claude-ai';
  static const myWebsite = '/app/my-website';
  static const ecommerce = '/app/ecommerce-website';
  static const notifications = '/app/notifications';
  static const notices = '/app/notices';
  static const support = '/app/users';
  static const track = '/app/track-order';
  static const payoutInvoices = '/app/billing/payout-invoices';

  /// One payout invoice, by its id or its number.
  static String payoutInvoice(Object idOrNumber) =>
      '$payoutInvoices?invoice=${Uri.encodeQueryComponent('$idOrNumber')}';

  static const cart = '/app/cart';

  /// Checkout of the whole cart.
  static const checkout = '/app/checkout';
  static const quickCheckout = '/app/checkout?quick=1';

  static const categories = '/app/items/category';
  static const favourites = '/app/favproducts';
  static const categoryProducts = '/app/productlist/';

  static String storeProducts(int id) => '/app/store-products/$id';

  /// The store in the address of a store's products, or null.
  static int? storeIn(String path) => int.tryParse(
    RegExp(r'^/app/store-products/(\d+)$').firstMatch(path)?[1] ?? '',
  );

  static String product(int id) => '/app/productdetails/$id';

  static String order(int id) => '/app/orders-details/$id';
  static bool isOrder(String path) =>
      RegExp(r'^/app/orders-details/\d+$').hasMatch(path);

  /// Track Order with the parcel already looked up.
  static String trackParcel(String consignment) =>
      '$track?consignment_id=${Uri.encodeQueryComponent(consignment)}';

  /// The order form of one product. A window on the website, a page here.
  static String quickOrder(int id) => '${product(id)}?quick=1';
}

class DropshipperMenuItem {
  const DropshipperMenuItem(
    this.path,
    this.label,
    this.icon, {
    this.bangla,
    this.children = const [],
  });

  final String path;
  final String label;
  final IconData icon;

  /// Left out where the website has no Bangla name either.
  final String? bangla;
  final List<DropshipperMenuItem> children;

  String title(bool inBangla) => inBangla ? bangla ?? label : label;
}

typedef DropshipperMenuSection = ({
  String title,
  List<DropshipperMenuItem> items,
});

typedef _P = DropshipperPaths;

/// Bottom tabs, in order.
const dropshipperTabs = [
  DropshipperMenuItem(_P.home, 'Home', Icons.home_rounded, bangla: 'হোম'),
  DropshipperMenuItem(
    _P.products,
    'Products',
    Icons.inventory_2_rounded,
    bangla: 'পণ্য',
  ),
  DropshipperMenuItem(
    _P.orders,
    'Orders',
    Icons.receipt_long_rounded,
    bangla: 'অর্ডার',
  ),
  DropshipperMenuItem(
    _P.withdraw,
    'Withdraw',
    Icons.account_balance_wallet_rounded,
    bangla: 'উত্তোলন',
  ),
  DropshipperMenuItem(
    _P.account,
    'Account',
    Icons.person_rounded,
    bangla: 'অ্যাকাউন্ট',
  ),
];

/// The website's sidebar.
const List<DropshipperMenuSection> dropshipperMenu = [
  (
    title: 'Browse',
    items: [
      DropshipperMenuItem(_P.home, 'Home', Icons.home_outlined, bangla: 'হোম'),
      DropshipperMenuItem(
        _P.takeCare,
        'Take Care Me',
        Icons.volunteer_activism_outlined,
      ),
      DropshipperMenuItem(
        _P.products,
        'All Products',
        Icons.inventory_2_outlined,
        bangla: 'সমস্ত পণ্য',
      ),
      DropshipperMenuItem(
        _P.weeklyTop,
        'Weekly Top Products',
        Icons.trending_up_rounded,
      ),
      DropshipperMenuItem(
        _P.leaderboard,
        'Product Leaderboard',
        Icons.emoji_events_outlined,
        bangla: 'পণ্য লিডারবোর্ড',
      ),
      DropshipperMenuItem(
        _P.categories,
        'All Categories',
        Icons.category_outlined,
      ),
      DropshipperMenuItem(_P.stores, 'All Store', Icons.apartment_rounded),
      DropshipperMenuItem(
        _P.sourcing,
        'Product Sourcing Request',
        Icons.manage_search_rounded,
      ),
      DropshipperMenuItem(
        _P.hireExperts,
        'Hire Experts',
        Icons.work_outline_rounded,
        children: [
          DropshipperMenuItem(
            _P.hireExperts,
            'Find Experts',
            Icons.work_outline_rounded,
          ),
          DropshipperMenuItem(
            _P.myHires,
            'My Hires',
            Icons.work_history_outlined,
          ),
        ],
      ),
      DropshipperMenuItem(
        _P.favourites,
        'Favourite Product',
        Icons.favorite_border_rounded,
        bangla: 'প্রিয় পণ্য',
      ),
      DropshipperMenuItem(
        _P.content,
        'Facebook Content',
        Icons.photo_library_outlined,
        bangla: 'ফেসবুক কনটেন্ট',
      ),
    ],
  ),
  (
    title: 'Sales',
    items: [
      DropshipperMenuItem(
        _P.orders,
        'Order List',
        Icons.receipt_long_outlined,
        bangla: 'অর্ডার তালিকা',
      ),
      DropshipperMenuItem(
        _P.track,
        'Track Order',
        Icons.local_shipping_outlined,
      ),
      DropshipperMenuItem(
        _P.salesAndProfit,
        'Sales & Profit',
        Icons.bar_chart_rounded,
        bangla: 'বিক্রয় এবং লাভ',
      ),
      DropshipperMenuItem(
        '/app/billing',
        'Transactions',
        Icons.swap_horiz_rounded,
        bangla: 'লেনদেন',
        children: [
          DropshipperMenuItem(
            _P.billing,
            'Payments',
            Icons.payments_outlined,
            bangla: 'পেমেন্ট',
          ),
          DropshipperMenuItem(
            _P.payoutInvoices,
            'Profit Payouts',
            Icons.request_quote_outlined,
          ),
        ],
      ),
      DropshipperMenuItem(_P.myTeam, 'My Team', Icons.groups_outlined),
      DropshipperMenuItem(
        _P.passiveIncome,
        'Passive Income',
        Icons.savings_outlined,
        bangla: 'প্যাসিভ ইনকাম',
      ),
      DropshipperMenuItem(
        '/app/withdraw-menu',
        'Withdraw',
        Icons.account_balance_wallet_outlined,
        bangla: 'টাকা উত্তোলন',
        children: [
          DropshipperMenuItem(
            '/app/add-payment-account',
            'Add Payment Account',
            Icons.add_card_rounded,
            bangla: 'পেমেন্ট একাউন্ট যুক্ত করুন',
          ),
          DropshipperMenuItem(
            _P.withdraw,
            'Withdraw',
            Icons.account_balance_wallet_outlined,
            bangla: 'টাকা উত্তোলন',
          ),
        ],
      ),
    ],
  ),
  (
    title: 'Learning',
    items: [
      DropshipperMenuItem(
        _P.guideline,
        'Sales Guideline',
        Icons.menu_book_rounded,
        bangla: 'বিক্রয় গাইডলাইন',
      ),
      DropshipperMenuItem(
        _P.learningVideo,
        'Learning Video',
        Icons.ondemand_video_rounded,
        bangla: 'শিক্ষণ ভিডিও',
      ),
      DropshipperMenuItem(
        _P.faq,
        'General Questions',
        Icons.help_outline_rounded,
        bangla: 'সাধারণ প্রশ্ন',
      ),
    ],
  ),
  (
    title: 'Store & Support',
    items: [
      DropshipperMenuItem(
        _P.storeProfile,
        'My Store',
        Icons.storefront_outlined,
      ),
      DropshipperMenuItem(
        _P.facebookPages,
        'Facebook Page',
        Icons.facebook_rounded,
      ),
      DropshipperMenuItem(_P.claudeAi, 'Claude AI', Icons.smart_toy_outlined),
      DropshipperMenuItem(
        _P.myWebsite,
        'My Website (API)',
        Icons.language_rounded,
      ),
      DropshipperMenuItem(
        _P.ecommerce,
        'Get Ecommerce Website',
        Icons.shopping_bag_outlined,
      ),
      DropshipperMenuItem(
        _P.notifications,
        'Notifications',
        Icons.notifications_none_rounded,
      ),
      DropshipperMenuItem(
        _P.notices,
        'Notice Board',
        Icons.campaign_outlined,
        bangla: 'বিজ্ঞপ্তি বোর্ড',
      ),
      DropshipperMenuItem(
        _P.support,
        'Support Ticket',
        Icons.support_agent_rounded,
        bangla: 'সাপোর্ট টিকেট',
      ),
      DropshipperMenuItem(
        _P.partnership,
        'মার্কেটার পার্টনারশিপ',
        Icons.handshake_outlined,
      ),
      DropshipperMenuItem(
        '/app/change-password',
        'Change Password',
        Icons.key_rounded,
      ),
    ],
  ),
];

/// The menu entry of [path], also for pages that are not in the menu.
DropshipperMenuItem dropshipperPage(String path) {
  final plain = path.split('?').first;
  for (final section in dropshipperMenu) {
    for (final item in section.items) {
      for (final child in item.children) {
        if (child.path == plain) return child;
      }
      if (item.path == plain) return item;
    }
  }
  if (plain == DropshipperPaths.account) return dropshipperTabs.last;
  if (plain == DropshipperPaths.cart) {
    return DropshipperMenuItem(
      plain,
      'Cart',
      Icons.shopping_cart_outlined,
      bangla: 'কার্ট',
    );
  }
  if (plain.startsWith(DropshipperPaths.categoryProducts)) {
    return DropshipperMenuItem(
      plain,
      'Products',
      Icons.category_outlined,
      bangla: 'পণ্য',
    );
  }
  if (DropshipperPaths.storeIn(plain) != null) {
    return DropshipperMenuItem(
      plain,
      'Store Products',
      Icons.storefront_outlined,
      bangla: 'স্টোরের পণ্য',
    );
  }
  if (plain == DropshipperPaths.checkout) {
    return DropshipperMenuItem(
      plain,
      'Checkout',
      Icons.shopping_cart_checkout_rounded,
      bangla: 'চেকআউট',
    );
  }
  if (path.endsWith('?quick=1')) {
    return DropshipperMenuItem(
      plain,
      'Quick Order',
      Icons.bolt_rounded,
      bangla: 'কুইক অর্ডার',
    );
  }
  if (DropshipperPaths.isOrder(plain)) {
    return DropshipperMenuItem(
      plain,
      'Order Details',
      Icons.receipt_long_outlined,
      bangla: 'অর্ডারের বিস্তারিত',
    );
  }
  if (plain.startsWith('/app/productdetails/')) {
    return DropshipperMenuItem(
      plain,
      'Product Details',
      Icons.inventory_2_outlined,
      bangla: 'পণ্যের বিস্তারিত',
    );
  }
  return DropshipperMenuItem(plain, 'ResellerBrain', Icons.web_rounded);
}
