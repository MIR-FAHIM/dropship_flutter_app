import 'dart:async';

import 'package:get/get.dart';

import '../../../../services/auth_service.dart';
import '../../lead_admin/view/lead_admin_helpers.dart'
    show dateParam, dhakaToday;
import '../model/activity_report.dart';
import '../model/activity_text.dart';
import '../repository/activity_report_repository.dart';

class ActivityReportController extends GetxController {
  ActivityReportController({
    required ActivityReportRepository repository,
    required AuthService authService,
  }) : _repository = repository,
       _authService = authService;

  factory ActivityReportController.create() => ActivityReportController(
    repository: ActivityReportRepository(),
    authService: Get.find<AuthService>(),
  );

  final ActivityReportRepository _repository;
  final AuthService _authService;

  /// Bangla first, like the web.
  final bangla = true.obs;
  final period = 'day'.obs;
  final date = dhakaToday().obs;
  final hideZero = true.obs;

  final report = Rxn<ActivityReport>();

  /// The period before, to compare with. It comes a moment later.
  final before = Rxn<ActivityReport>();
  final isLoading = false.obs;
  final error = RxnString();

  static const ranges = [14, 30, 90];
  final range = 30.obs;
  final points = Rxn<ActivityPoints>();
  final isLoadingPoints = false.obs;
  final pointsError = RxnString();
  final showDays = false.obs;

  /// The day under the finger on the chart.
  final pointedDay = RxnString();

  int _reportTurn = 0;
  int _pointsTurn = 0;

  ActivityText get text => ActivityText(bangla: bangla.value);
  String get dateText => dateParam(date.value);
  bool get running => isRunning(date.value, period.value);

  /// The next period has started.
  bool get canGoNext => !running;

  String get token {
    final token = _authService.currentUser.value.token ?? '';
    if (token.isEmpty) {
      throw Exception('Your login session is missing an access token.');
    }
    return token;
  }

  /// The page is opened: today again, with fresh numbers.
  Future<void> open() {
    period.value = 'day';
    date.value = dhakaToday();
    return refreshAll();
  }

  Future<void> refreshAll() => Future.wait([loadReport(), loadPoints()]);

  void setPeriod(String value) {
    if (value == period.value) return;
    period.value = value;
    unawaited(loadReport());
  }

  void setDate(DateTime value) {
    final today = dhakaToday();
    date.value = value.isAfter(today) ? today : value;
    unawaited(loadReport());
  }

  void move(int step) => setDate(shiftPeriod(date.value, period.value, step));

  /// A day of the chart or the list, "2026-12-30".
  void openDay(String day) {
    final parsed = DateTime.tryParse(day);
    if (parsed == null) return;
    pointedDay.value = null;
    if (period.value == 'day' && dateText == day) return;
    period.value = 'day';
    setDate(parsed);
  }

  Future<void> loadReport() async {
    final turn = ++_reportTurn;
    final wanted = (period.value, date.value);
    isLoading.value = true;
    error.value = null;
    before.value = null;
    try {
      final now = await _fetchReport(wanted.$1, wanted.$2);
      if (turn != _reportTurn) return;
      report.value = now;
    } catch (e) {
      if (turn != _reportTurn) return;
      report.value = null;
      error.value = _message(e);
      return;
    } finally {
      if (turn == _reportTurn) isLoading.value = false;
    }
    try {
      final old = await _fetchReport(
        wanted.$1,
        shiftPeriod(wanted.$2, wanted.$1, -1),
      );
      if (turn == _reportTurn) before.value = old;
    } catch (_) {
      // The report is complete without the comparison.
    }
  }

  Future<ActivityReport> _fetchReport(String period, DateTime day) async =>
      ActivityReport.fromJson(
        _data(await _repository.getReport(period, dateParam(day), token)),
      );

  void setRange(int days) {
    if (days == range.value) return;
    range.value = days;
    unawaited(loadPoints());
  }

  Future<void> loadPoints() async {
    final turn = ++_pointsTurn;
    final today = dhakaToday();
    isLoadingPoints.value = true;
    pointsError.value = null;
    try {
      final data = _data(
        await _repository.getPoints(
          dateParam(shiftPeriod(today, 'day', 1 - range.value)),
          dateParam(today),
          token,
        ),
      );
      if (turn != _pointsTurn) return;
      pointedDay.value = null;
      points.value = ActivityPoints.fromJson(data);
    } catch (e) {
      if (turn == _pointsTurn) pointsError.value = _message(e);
    } finally {
      if (turn == _pointsTurn) isLoadingPoints.value = false;
    }
  }

  /// Returns null when saved, otherwise what went wrong.
  Future<String?> savePoints(Map<String, int> values) async {
    try {
      _data(await _repository.savePoints(values, token));
    } catch (e) {
      return _message(e);
    }
    unawaited(refreshAll());
    return null;
  }

  Future<ActivityPeople> people(String key, {String userType = ''}) async =>
      ActivityPeople.fromJson(
        _data(
          await _repository.getPeople(
            key,
            period.value,
            dateText,
            token,
            userType: userType,
          ),
        ),
      );

  Map<String, dynamic> _data(Map<String, dynamic> response) {
    final data = response['data'];
    if (response['status'] == 'success' && data is Map) {
      return Map<String, dynamic>.from(data);
    }
    throw Exception(
      response['message']?.toString() ?? 'Could not load the report.',
    );
  }

  static String _message(Object error) =>
      '$error'.replaceFirst(RegExp(r'^(\w*Exception: ?)+'), '');
}

/// One "who did it" sheet.
class ActivityPeopleController extends GetxController {
  ActivityPeopleController(this._report, this.line);

  final ActivityReportController _report;
  final ActivityLine line;

  final userType = ''.obs;
  final people = Rxn<ActivityPeople>();
  final failed = false.obs;
  int _turn = 0;

  ActivityText get text => _report.text;

  /// Kinds of people to choose from.
  List<String> get types => [
    for (final type in activityTypes.keys)
      if ((line.byType[type]?.events ?? 0) > 0) type,
  ];

  @override
  void onInit() {
    super.onInit();
    unawaited(load());
  }

  void choose(String type) {
    if (type == userType.value) return;
    userType.value = type;
    unawaited(load());
  }

  Future<void> load() async {
    final turn = ++_turn;
    people.value = null;
    failed.value = false;
    try {
      final found = await _report.people(line.key, userType: userType.value);
      if (turn == _turn) people.value = found;
    } catch (_) {
      if (turn == _turn) failed.value = true;
    }
  }
}

/// The "set points" sheet.
class ActivityPointsController extends GetxController {
  ActivityPointsController(this._report, List<ActivityPointRule> table)
    : rules = table.where((r) => r.editable).toList() {
    for (final rule in rules) {
      values[rule.key] = rule.points;
    }
  }

  static const most = 100;

  final ActivityReportController _report;
  final List<ActivityPointRule> rules;
  final values = <String, int>{}.obs;
  final isSaving = false.obs;

  ActivityText get text => _report.text;

  bool get changed => rules.any((r) => values[r.key] != r.points);

  void add(String key, int step) =>
      values[key] = ((values[key] ?? 0) + step).clamp(0, most);

  void startAgain() {
    for (final rule in rules) {
      values[rule.key] = rule.start;
    }
  }

  Future<String?> save() async {
    isSaving.value = true;
    try {
      return await _report.savePoints(Map.of(values));
    } finally {
      isSaving.value = false;
    }
  }
}
