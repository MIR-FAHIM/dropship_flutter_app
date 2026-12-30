import 'dart:async';

import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../home_dropshipper/controller/home_dropshipper_controller.dart';
import '../model/leaderboard_row.dart';
import '../repository/products_dropshipper_repository.dart';

class LeaderboardController extends GetxController {
  LeaderboardController(this._repository, this.root);

  final ProductsDropshipperRepository _repository;
  final RootDropshipperController root;

  static const periods = {
    'today': 'Today',
    'week': 'Last 7 Days',
    'month': 'This Month',
    'all': 'All Time',
    'custom': 'Custom',
  };
  static const limits = [10, 20, 50, 100];

  final period = 'week'.obs;
  final limit = 10.obs;
  final range = Rx<DateRange>(
    HomeDropshipperController.leaderboardRange('week'),
  );

  final rows = <LeaderboardRow>[].obs;
  final loading = true.obs;
  final failed = false.obs;

  final search = ''.obs;

  /// all, rising or new
  final view = 'all'.obs;

  int _request = 0;

  @override
  void onInit() {
    super.onInit();
    unawaited(load());
  }

  void choosePeriod(String value) {
    root.tracker.track('leaderboard.period_change', value: value);
    period.value = value;
    range.value = HomeDropshipperController.leaderboardRange(value);
    unawaited(load());
  }

  void chooseDates(DateTime start, DateTime end) {
    final days = {
      'start_date': LeaderboardRow.day(start),
      'end_date': LeaderboardRow.day(end),
    };
    root.tracker.track(
      'leaderboard.custom_date',
      value: '${days['start_date']} - ${days['end_date']}',
    );
    period.value = 'custom';
    range.value = days;
    unawaited(load());
  }

  void chooseLimit(int value) {
    if (value == limit.value) return;
    limit.value = value;
    unawaited(load());
  }

  Future<void> load() async {
    final request = ++_request;
    loading.value = true;
    final before = LeaderboardRow.before(range.value);
    final (now, old) = await (
      _repository.leaderboard(limit.value, range.value),
      before == null
          ? Future<ApiReply?>.value()
          : _repository.leaderboard(100, before),
    ).wait;
    if (isClosed || request != _request) return;
    loading.value = false;
    failed.value = !now.ok;
    // Without the period before, the list only misses the rank changes.
    rows.value = LeaderboardRow.build(
      asRows(now.dataMap['leaderboard']),
      old != null && old.ok ? asRows(old.dataMap['leaderboard']) : null,
    );
  }

  bool get compared => rows.any((row) => row.moved != null || row.isNew);

  int countOf(String view) => _in(view).length;

  Iterable<LeaderboardRow> _in(String view) => switch (view) {
    'rising' => rows.where((row) => (row.moved ?? 0) > 0),
    'new' => rows.where((row) => row.isNew),
    _ => rows,
  };

  List<LeaderboardRow> get shown {
    final term = search.value.trim().toLowerCase();
    return _in(compared ? view.value : 'all')
        .where(
          (row) =>
              term.isEmpty ||
              '${row.product?.name} ${row.product?.sku}'.toLowerCase().contains(
                term,
              ),
        )
        .toList();
  }

  void clearFilters() {
    search.value = '';
    view.value = 'all';
  }
}
