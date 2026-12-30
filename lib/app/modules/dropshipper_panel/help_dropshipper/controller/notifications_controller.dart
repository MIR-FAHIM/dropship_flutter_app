import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../../services/auth_service.dart';
import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/bangla.dart';
import '../../common/paged_rows.dart';
import '../repository/help_dropshipper_repository.dart';

typedef NotificationCounts = ({int total, int unread, int read});

/// Every notification of the dropshipper. The bell shows the newest five.
class NotificationsController extends GetxController {
  NotificationsController(this._repository, this.root);

  final HelpDropshipperRepository _repository;
  final RootDropshipperController root;

  /// `is_seen` of the request → its name.
  static const tabs = {'': 'All', '0': 'Unread', '1': 'Read'};

  final tab = ''.obs;
  final type = ''.obs;
  final module = ''.obs;
  final search = ''.obs;
  final searchField = TextEditingController();

  final counts = Rxn<NotificationCounts>();
  final markingAll = false.obs;

  /// Notifications whose change is on its way.
  final busy = <int>{}.obs;

  late final rows = PagedRows<Map<String, dynamic>>(
    fetch: (page) async {
      final reply = await _repository.notifications(_userId, {
        'page': '$page',
        if (tab.isNotEmpty) 'is_seen': tab.value,
        if (type.isNotEmpty) 'type': type.value,
        if (module.isNotEmpty) 'module': module.value,
        if (search.isNotEmpty) 'search': search.value,
      });
      if (reply.ok && !isClosed) {
        final summary = asMap(reply.dataMap['summary']);
        int count(String key) => asNumber(summary[key]).toInt();
        counts.value = (
          total: count('total_count'),
          unread: count('unread_count'),
          read: count('read_count'),
        );
      }
      return reply;
    },
    page: (reply) => asMap(reply.dataMap['notifications']),
    parse: (row) => row,
    idOf: idOf,
    failed: 'Failed to load notifications.',
  );

  Timer? _typing;

  int get _userId => Get.find<AuthService>().currentUser.value.id ?? 0;

  bool get hasFilter =>
      type.isNotEmpty || module.isNotEmpty || search.isNotEmpty;

  static int idOf(Map<String, dynamic> item) => asNumber(item['id']).toInt();

  @override
  void onInit() {
    super.onInit();
    String? before;
    void opened(String path) {
      final last = before;
      before = path;
      if (path != DropshipperPaths.notifications) return;
      // Back from the page a notification opened keeps the place.
      if (last == null || dropshipperTabs.any((tab) => tab.path == last)) {
        unawaited(rows.load(quiet: true));
      }
    }

    ever(root.path, opened);
    opened(root.path.value);
    // Something changed in the bell's own list.
    ever(root.unreadCount, (unread) {
      if (root.path.value == DropshipperPaths.notifications &&
          counts.value != null &&
          counts.value!.unread != unread) {
        unawaited(rows.load(quiet: true));
      }
    });
  }

  @override
  void onClose() {
    _typing?.cancel();
    searchField.dispose();
    rows.dispose();
    super.onClose();
  }

  void _choose(RxString filter, String value) {
    if (filter.value == value) return;
    filter.value = value;
    unawaited(rows.load());
  }

  void chooseTab(String value) => _choose(tab, value);
  void chooseType(String value) => _choose(type, value);
  void chooseModule(String value) => _choose(module, value);

  void typed(String text) {
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 400), () => submit(text));
  }

  void submit(String text) {
    _typing?.cancel();
    _choose(search, text.trim());
  }

  void clearFilters() {
    _typing?.cancel();
    searchField.clear();
    search.value = type.value = module.value = '';
    unawaited(rows.load());
  }

  Future<void> toggle(Map<String, dynamic> item) async {
    final id = idOf(item);
    if (!busy.add(id)) return;
    final seen = !RootDropshipperController.isRead(item);
    root.tracker.track('notification.click', subjectId: id);
    final reply = await _repository.setSeen(id, _userId, seen: seen);
    if (isClosed) return;
    busy.remove(id);
    if (!reply.ok) {
      showLeadSnack(reply.problem('Notification update failed'), error: true);
      return;
    }
    final index = rows.items.indexWhere((row) => idOf(row) == id);
    if (index >= 0) rows.items[index] = {...rows.items[index], 'is_seen': seen};
    if (counts.value case final now?) {
      final change = seen ? 1 : -1;
      counts.value = (
        total: now.total,
        unread: now.unread - change,
        read: now.read + change,
      );
    }
    // It left this tab, and the rows after it moved up.
    if (tab.isNotEmpty) unawaited(rows.load(quiet: true));
    unawaited(root.loadNotifications());
  }

  /// Opens its page, and marks it read.
  void open(Map<String, dynamic> item) {
    final target = RootDropshipperController.notificationPage(item);
    if (target == null) return;
    if (!RootDropshipperController.isRead(item)) unawaited(toggle(item));
    root.open(target);
  }

  Future<void> markAllRead() async {
    if (markingAll.value) return;
    markingAll.value = true;
    final done = await root.markAllRead();
    if (isClosed) return;
    markingAll.value = false;
    if (!done) return;
    showLeadSnack('All notifications marked as read');
    unawaited(rows.load(quiet: true));
  }
}
