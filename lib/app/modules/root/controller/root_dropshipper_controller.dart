import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../api_providers/json_api.dart';
import '../../../common/custom_widget/logout_button.dart';
import '../../../common/site_links.dart';
import '../../../routes/app_pages.dart';
import '../../../services/activity_tracker.dart';
import '../../../services/auth_service.dart';
import '../../../services/outside_link_service.dart';
import '../../../services/session_service.dart';
import '../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../dropshipper_panel/common/bangla.dart';
import '../model/dropshipper_menu.dart';
import '../model/outside_page.dart';
import '../repository/root_dropshipper_repository.dart';

/// The dropshipper panel's frame: which page is open, account, balance, cart
/// and notifications.
class RootDropshipperController extends GetxController {
  RootDropshipperController(this._repository);

  final RootDropshipperRepository _repository;
  final _auth = Get.find<AuthService>();
  final _session = Get.find<SessionService>();
  final _links = Get.find<OutsideLinkService>();
  final _storage = GetStorage();
  final tracker = ActivityTracker();
  final scaffoldKey = GlobalKey<ScaffoldState>();

  /// The open page, as its website address.
  final path = DropshipperPaths.home.obs;
  final _back = <String>[];

  /// As the API has it; empty until its first answer.
  RxMap<String, dynamic> get account => _session.user;

  final balance = Rxn<num>();
  final balanceLoading = false.obs;
  final showBalance = false.obs;

  final cartCount = 0.obs;

  final notifications = <Map<String, dynamic>>[].obs;
  final notificationsLoading = false.obs;
  final unreadCount = 0.obs;

  final inBangla = false.obs;
  static const _languageKey = 'dropshipper_language';

  int? get _userId => _auth.currentUser.value.id;

  int get tabIndex => dropshipperTabs.indexWhere((t) => t.path == path.value);

  String get name {
    final stored = asMap(_auth.currentUser.value.toJson()['user']);
    final value = '${account['name'] ?? stored['name'] ?? ''}'.trim();
    return value.isEmpty ? 'My Account' : value;
  }

  String get phone {
    final stored = asMap(_auth.currentUser.value.toJson()['user']);
    return '${account['phone'] ?? stored['phone'] ?? ''}'.trim();
  }

  String get email {
    final stored = asMap(_auth.currentUser.value.toJson()['user']);
    return '${account['email'] ?? stored['email'] ?? ''}'.trim();
  }

  String get initials => name.characters.take(2).toString().toUpperCase();

  @override
  void onInit() {
    super.onInit();
    inBangla.value = _storage.read<bool>(_languageKey) ?? false;
    final returnPage = _auth.takeReturnPage();
    final tapped = _links.attach(
      open: openFromOutside,
      news: loadNotifications,
    );
    open(tapped ?? returnPage ?? DropshipperPaths.home);
    unawaited(refreshFrame());
  }

  @override
  void onClose() {
    _links.detach(openFromOutside);
    tracker.dispose();
    super.onClose();
  }

  /* ------------------------------------------------------------- pages */

  void open(String target) {
    if (target != path.value) {
      final isTab = dropshipperTabs.any((tab) => tab.path == target);
      if (isTab) {
        _back.clear();
        if (target != DropshipperPaths.home) _back.add(DropshipperPaths.home);
      } else {
        _back.add(path.value);
      }
      path.value = target;
    }
    _opened();
  }

  /// A tapped push message or link: whatever lies over the panel closes first.
  void openFromOutside(String target) {
    Get.until(
      (route) =>
          route.settings.name == Routes.ROOT_DROPSHIPPER || route.isFirst,
    );
    final samePage = target.split('?').first == path.value.split('?').first;
    if (samePage) path.value = target;
    open(target);
  }

  /// False when there is nothing to go back to, so the app may close.
  bool goBack() {
    final scaffold = scaffoldKey.currentState;
    if (scaffold != null && scaffold.isDrawerOpen) {
      scaffold.closeDrawer();
      return true;
    }
    if (_back.isEmpty) return false;
    path.value = _back.removeLast();
    _opened();
    return true;
  }

  /// Back now goes to Home: the steps before are finished.
  void forgetPages() => _back
    ..clear()
    ..add(DropshipperPaths.home);

  void _opened() {
    _auth.panelPage = path.value;
    tracker.pageView(path.value.split('?').first);
    unawaited(_session.check());
  }

  void openOnWebsite() => SiteLinks.openSite(path.value);

  void setBangla(bool value) {
    inBangla.value = value;
    unawaited(_storage.write(_languageKey, value));
  }

  Future<void> logout() => confirmLogout(
    beforeLogout: () {
      tracker.track('auth.logout');
      tracker.flush(); // Now, while the login token still exists.
    },
  );

  /* -------------------------------------------------------------- data */

  Future<void> loadAccount() => _session.check(force: true);

  Future<void> refreshFrame() =>
      Future.wait([loadBalance(), loadCart(), loadNotifications()]);

  Future<void> loadBalance() async {
    final userId = _userId;
    if (userId == null) return;
    balanceLoading.value = true;
    final reply = await _repository.balance(userId);
    if (isClosed) return;
    balanceLoading.value = false;
    balance.value = reply.ok
        ? asNumber(asMap(reply.dataMap['balance'])['balance'])
        : null;
  }

  Future<void> loadCart() async {
    final userId = _userId;
    if (userId == null) return;
    final reply = await _repository.cart(userId);
    if (isClosed || !reply.ok) return;
    cartCount.value = asNumber(reply.dataMap['total_items']).toInt();
  }

  Future<void> openCart() async {
    await loadCart();
    if (isClosed) return;
    if (cartCount.value > 0) {
      open(DropshipperPaths.cart);
    } else {
      showLeadSnack(
        inBangla.value ? 'আপনার কার্ট খালি!' : 'Your cart is empty!',
        warning: true,
      );
    }
  }

  Future<void> loadNotifications() async {
    final userId = _userId;
    if (userId == null) return;
    notificationsLoading.value = true;
    final reply = await _repository.notifications(userId);
    if (isClosed) return;
    notificationsLoading.value = false;
    if (!reply.ok) return;
    notifications.value = asRows(
      reply.dataMap['notifications'],
    ).take(5).toList();
    unreadCount.value = asNumber(
      asMap(reply.dataMap['summary'])['unread_count'],
    ).toInt();
  }

  /// The panel page a notification opens, or null. Only our own pages.
  static String? notificationPage(Map<String, dynamic> item) =>
      OutsidePage.ofNotification(item);

  static bool isRead(Map<String, dynamic> item) =>
      item['is_seen'] == true || item['is_seen'] == 1;

  Future<void> openNotification(Map<String, dynamic> item) async {
    final target = notificationPage(item);
    if (target != null) open(target);
    final id = int.tryParse('${item['id']}');
    final userId = _userId;
    if (id == null || userId == null || isRead(item)) return;
    final reply = await _repository.markRead(id, userId);
    if (isClosed) return;
    if (reply.ok) {
      await loadNotifications();
    } else {
      showLeadSnack(reply.problem('Notification update failed'), error: true);
    }
  }

  /// False when it did not work.
  Future<bool> markAllRead() async {
    final userId = _userId;
    if (userId == null) return false;
    final reply = await _repository.markAllRead(userId);
    if (isClosed) return false;
    if (reply.ok) {
      await loadNotifications();
    } else {
      showLeadSnack(
        reply.problem('Failed to mark all notifications as read'),
        error: true,
      );
    }
    return reply.ok;
  }
}
