import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../../services/auth_service.dart';
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/bangla.dart';
import '../model/dropship_order.dart';
import '../repository/orders_dropshipper_repository.dart';

enum OrderPeriod {
  all('All dates'),
  today('Today'),
  yesterday('Yesterday'),
  custom('Date range');

  const OrderPeriod(this.label);

  final String label;
}

/// The order list. It stays while the panel is open: Back from an order shows
/// the same place with the same filters.
class OrderListController extends GetxController {
  OrderListController(this._repository, this.root);

  final OrdersDropshipperRepository _repository;
  final RootDropshipperController root;

  final orders = <DropshipOrder>[].obs;
  final total = 0.obs;
  final loading = true.obs;
  final loadingMore = false.obs;
  final problem = ''.obs;

  /// Orders per "section" and "section.stage", with the other filters applied.
  final counts = <String, int>{}.obs;

  final search = ''.obs;
  final section = ''.obs;
  final stage = ''.obs;
  final status = 0.obs;
  final period = OrderPeriod.all.obs;
  final range = Rxn<DateTimeRange>();

  final searchField = TextEditingController();
  final scroll = ScrollController();

  Timer? _typing;
  int _page = 0;
  int _lastPage = 1;

  /// Goes up with every new list, so a late answer to an old one is dropped.
  int _request = 0;
  String? _before;

  bool get hasFilter =>
      search.isNotEmpty ||
      section.isNotEmpty ||
      status.value != 0 ||
      period.value != OrderPeriod.all;

  @override
  void onInit() {
    super.onInit();
    scroll.addListener(_nearEnd);
    ever(root.path, _opened);
    _opened(root.path.value);
  }

  @override
  void onClose() {
    _typing?.cancel();
    searchField.dispose();
    scroll.dispose();
    super.onClose();
  }

  void _opened(String path) {
    final before = _before;
    _before = path;
    if (path != DropshipperPaths.orders) return;
    if (before == null) {
      unawaited(load());
    } else if (!DropshipperPaths.isOrder(before) &&
        !before.startsWith(DropshipperPaths.track)) {
      // Not back from an order: there may be new ones.
      unawaited(load(quiet: true));
    }
  }

  void typed(String text) {
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 400), () => submit(text));
  }

  void submit(String text) {
    _typing?.cancel();
    final wanted = _latin(text.trim());
    if (wanted == search.value) return;
    // Never the customer's name or phone.
    root.tracker.track(
      'orders.search',
      value: wanted.isEmpty ? 'cleared' : 'search',
    );
    search.value = wanted;
    unawaited(load());
  }

  /// ০১৭… → 017…, but a Bangla name stays as it is.
  static String _latin(String text) {
    if (RegExp('[ঀ-৥ৰ-৿]').hasMatch(text)) return text;
    return latinDigits(text);
  }

  void chooseSection(String key, [String stageKey = '']) {
    if (key == section.value && stageKey == stage.value) return;
    root.tracker.track(
      'orders.filter',
      value:
          'section:${key.isEmpty ? 'all' : key}'
          '${stageKey.isEmpty ? '' : '/$stageKey'}',
    );
    section.value = key;
    stage.value = stageKey;
    unawaited(load());
  }

  void chooseStatus(int id) {
    if (id == status.value) return;
    root.tracker.track(
      'orders.filter',
      value: 'status:${id == 0 ? 'all' : id}',
    );
    status.value = id;
    unawaited(load());
  }

  /// [days] only with [OrderPeriod.custom].
  void choosePeriod(OrderPeriod value, [DateTimeRange? days]) {
    if (value == period.value && days == range.value) return;
    root.tracker.track('orders.filter', value: 'period:${value.name}');
    period.value = value;
    range.value = days;
    unawaited(load());
  }

  void clearFilters() {
    _typing?.cancel();
    searchField.clear();
    search.value = '';
    section.value = '';
    stage.value = '';
    status.value = 0;
    period.value = OrderPeriod.all;
    range.value = null;
    unawaited(load());
  }

  Future<void> load({bool quiet = false}) async {
    _request++;
    loadingMore.value = false;
    if (!quiet) {
      loading.value = true;
      if (scroll.hasClients) scroll.jumpTo(0);
    }
    await _fetch(1);
  }

  Future<void> loadMore() async {
    if (loading.value || loadingMore.value || _page >= _lastPage) return;
    loadingMore.value = true;
    await _fetch(_page + 1);
  }

  static String day(DateTime date) => date.toIso8601String().split('T').first;

  Future<void> _fetch(int page) async {
    final userId = Get.find<AuthService>().currentUser.value.id;
    if (userId == null) return;
    final request = _request;
    final days = range.value;
    final reply = await _repository.orders(userId, {
      'page': '$page',
      'per_page': '15',
      if (search.isNotEmpty) 'search': search.value,
      if (status.value != 0) 'status': '${status.value}',
      if (section.isNotEmpty) 'section': section.value,
      if (stage.isNotEmpty) 'stage': stage.value,
      if (period.value != OrderPeriod.all) 'period': period.value.name,
      if (days != null) ...{
        'date_from': day(days.start),
        'date_to': day(days.end),
      },
    });
    if (isClosed || request != _request) return;
    loading.value = false;
    loadingMore.value = false;
    problem.value = reply.ok ? '' : reply.problem('অর্ডার আনা যায়নি।');
    if (!reply.ok) {
      if (page == 1) orders.clear();
      return;
    }
    final data = reply.dataMap;
    final rows = asRows(data).map(DropshipOrder.fromJson);
    final journey = asMap(data['journey_counts']);
    final sections = asMap(journey['sections']);
    counts.value = {
      '': asNumber(sections['all']).toInt(),
      for (final entry in {...sections, ...asMap(journey['stages'])}.entries)
        entry.key: asNumber(entry.value).toInt(),
    };
    _page = page;
    _lastPage = asNumber(data['last_page'] ?? 1).toInt();
    total.value = asNumber(data['total']).toInt();
    if (page == 1) {
      orders.value = rows.toList();
    } else {
      // An order added meanwhile moves the others: show each only once.
      final shown = {for (final order in orders) order.id};
      orders.addAll(rows.where((order) => shown.add(order.id)));
    }
  }

  void _nearEnd() {
    if (scroll.position.extentAfter < 900 && problem.isEmpty) {
      unawaited(loadMore());
    }
  }

  void open(DropshipOrder order) => root.open(DropshipperPaths.order(order.id));
}
