/// GET reports/activity: what happened in one day, week or month.
class ActivityReport {
  const ActivityReport({
    required this.period,
    required this.from,
    required this.periodEnd,
    required this.points,
    required this.lines,
  });

  factory ActivityReport.fromJson(Map<String, dynamic> json) => ActivityReport(
    period: json['period']?.toString() ?? 'day',
    from: _time(json['from']),
    periodEnd: _time(json['period_end']),
    points: _int(json['points']),
    lines: _maps(json['lines']).map(ActivityLine.fromJson).toList(),
  );

  final String period;
  final DateTime? from;
  final DateTime? periodEnd;
  final int points;
  final List<ActivityLine> lines;

  ActivityLine? line(String key) {
    for (final line in lines) {
      if (line.key == key) return line;
    }
    return null;
  }
}

/// One activity, for example "orders placed".
class ActivityLine {
  const ActivityLine({
    required this.key,
    required this.section,
    required this.events,
    required this.users,
    required this.byType,
    required this.pointsEach,
    required this.dailyLimit,
    required this.points,
  });

  factory ActivityLine.fromJson(Map<String, dynamic> json) {
    final types = json['by_type']; // an empty list when nobody did it
    return ActivityLine(
      key: json['key']?.toString() ?? '',
      section: json['section']?.toString() ?? '',
      events: _int(json['events']),
      users: _int(json['users']),
      byType: {
        if (types is Map)
          for (final MapEntry(:key, :value) in types.entries)
            if (value is Map)
              '$key': (
                events: _int(value['events']),
                users: _int(value['users']),
              ),
      },
      pointsEach: _int(json['points_each']),
      dailyLimit: _nullableInt(json['daily_limit']),
      points: _int(json['points']),
    );
  }

  final String key;
  final String section;

  /// How many times, and by how many people with an account.
  final int events;
  final int users;
  final Map<String, ({int events, int users})> byType;
  final int pointsEach;

  /// The most times one person's activity counts in a day.
  final int? dailyLimit;
  final int points;
}

/// GET reports/activity/{key}/users: who did one activity.
class ActivityPeople {
  const ActivityPeople({required this.rows, required this.truncated});

  factory ActivityPeople.fromJson(Map<String, dynamic> json) => ActivityPeople(
    rows: _maps(json['rows']).map(ActivityPerson.fromJson).toList(),
    truncated: json['truncated'] == true,
  );

  final List<ActivityPerson> rows;

  /// Only the first 200 are here.
  final bool truncated;
}

class ActivityPerson {
  const ActivityPerson({
    required this.userId,
    required this.name,
    required this.phone,
    required this.email,
    required this.userType,
    required this.times,
    required this.lastAt,
    required this.detail,
  });

  factory ActivityPerson.fromJson(Map<String, dynamic> json) => ActivityPerson(
    userId: _nullableInt(json['user_id']),
    name: _text(json['name']),
    phone: _text(json['phone']),
    email: _text(json['email']),
    userType: _text(json['user_type']),
    times: _int(json['times']),
    lastAt: _time(json['last_at']),
    detail: _text(json['detail']),
  );

  final int? userId;
  final String name;
  final String phone;
  final String email;
  final String userType;
  final int times;
  final DateTime? lastAt;

  /// For example the product, the error or the phone number that was tried.
  final String detail;
}

/// GET reports/activity/points: one total for every day.
class ActivityPoints {
  const ActivityPoints({
    required this.today,
    required this.from,
    required this.visitsSince,
    required this.days,
    required this.table,
  });

  factory ActivityPoints.fromJson(Map<String, dynamic> json) => ActivityPoints(
    today: _text(json['today']),
    from: _text(json['from']),
    visitsSince: _text(json['visits_since']),
    days: _maps(json['days']).map(ActivityDay.fromJson).toList(),
    table: _maps(json['table']).map(ActivityPointRule.fromJson).toList(),
  );

  /// Calendar days in Bangladesh, as "2026-12-30".
  final String today;
  final String from;

  /// Before this day visitors were not counted yet. Empty when unknown.
  final String visitsSince;
  final List<ActivityDay> days;
  final List<ActivityPointRule> table;

  ActivityDay? day(String? date) {
    for (final day in days) {
      if (day.day == date) return day;
    }
    return null;
  }

  ActivityDay? get best {
    ActivityDay? best;
    for (final day in days) {
      if (day.points > (best?.points ?? 0)) best = day;
    }
    return best;
  }

  /// Without today, which is not over yet.
  int get average {
    final full = days.where((d) => d.day != today).toList();
    if (full.isEmpty) return 0;
    return (full.fold(0, (sum, d) => sum + d.points) / full.length).round();
  }
}

class ActivityDay {
  const ActivityDay({
    required this.day,
    required this.points,
    required this.people,
    required this.orders,
    required this.registrations,
    required this.activities,
  });

  factory ActivityDay.fromJson(Map<String, dynamic> json) {
    final activities = json['activities'];
    return ActivityDay(
      day: _text(json['day']),
      points: _int(json['points']),
      people: _int(json['people']),
      orders: _int(json['orders']),
      registrations: _int(json['registrations']),
      activities: {
        if (activities is Map)
          for (final MapEntry(:key, :value) in activities.entries)
            '$key': _int(value),
      },
    );
  }

  final String day;
  final int points;
  final int people;
  final int orders;
  final int registrations;

  /// Points of each activity.
  final Map<String, int> activities;

  List<MapEntry<String, int>> top(int count) =>
      (activities.entries.toList()..sort((a, b) => b.value.compareTo(a.value)))
          .take(count)
          .toList();
}

/// How many points one activity gives.
class ActivityPointRule {
  const ActivityPointRule({
    required this.key,
    required this.section,
    required this.points,
    required this.start,
    required this.dailyLimit,
    required this.editable,
  });

  factory ActivityPointRule.fromJson(Map<String, dynamic> json) =>
      ActivityPointRule(
        key: _text(json['key']),
        section: _text(json['section']),
        points: _int(json['points']),
        start: _int(json['default']),
        dailyLimit: _nullableInt(json['daily_limit']),
        editable: json['editable'] == true,
      );

  final String key;
  final String section;
  final int points;

  /// The points it had before anyone changed them.
  final int start;
  final int? dailyLimit;
  final bool editable;
}

List<Map<String, dynamic>> _maps(dynamic value) => value is List
    ? [
        for (final item in value)
          if (item is Map) Map<String, dynamic>.from(item),
      ]
    : const [];

String _text(dynamic value) => value?.toString() ?? '';

int _int(dynamic value) => _nullableInt(value) ?? 0;

int? _nullableInt(dynamic value) =>
    value is num ? value.toInt() : int.tryParse('$value');

DateTime? _time(dynamic value) => DateTime.tryParse('$value');
