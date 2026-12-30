import '../../lead_admin/view/lead_admin_helpers.dart' show dhakaToday, toDhaka;
import 'activity_report.dart';
import 'activity_words.dart';

const activityPeriods = {
  'day': ('দিন', 'Day'),
  'week': ('সপ্তাহ', 'Week'),
  'month': ('মাস', 'Month'),
};

const activitySections = {
  'access': ('লগইন ও অ্যাকাউন্ট', 'Sign-in & accounts'),
  'orders': ('প্রোডাক্ট, কার্ট ও অর্ডার', 'Products, carts & orders'),
  'tools': ('বিক্রির টুলস ও প্যানেল', 'Selling tools & panel'),
  'partners': (
    'মার্কেটার, এক্সপার্ট ও সাপ্লায়ার',
    'Marketers, experts & suppliers',
  ),
  'leads': ('লিড ও যোগাযোগ', 'Leads & contact'),
  'money': ('টাকা ও KYC', 'Money & KYC'),
};

/// (Bangla, one in English, many in English), in the order of the sentences.
const activityTypes = {
  'dropshipper': ('ড্রপশিপার', 'dropshipper', 'dropshippers'),
  'marketer': ('মার্কেটার', 'marketer', 'marketers'),
  'vendor': ('সাপ্লায়ার', 'supplier', 'suppliers'),
  'admin': ('টিম মেম্বার', 'team member', 'team members'),
  'other': ('অন্যান্য ইউজার', 'other user', 'other users'),
  'guest': ('লগইন ছাড়া', 'without login', 'without login'),
};

/// Lines about something that went wrong.
const activityFailures = {
  'order_failed',
  'login_wrong_password',
  'login_blocked',
  'login_unknown_account',
  'registration_failed',
  'went_quiet',
};

// ---------- days in Bangladesh ----------

/// The day [step] periods away; months start on their first day.
DateTime shiftPeriod(DateTime day, String period, int step) => switch (period) {
  'month' => DateTime(day.year, day.month + step),
  'week' => DateTime(day.year, day.month, day.day + 7 * step),
  _ => DateTime(day.year, day.month, day.day + step),
};

/// First day of the day, week (from Saturday) or month that holds [day].
DateTime startOfPeriod(DateTime day, String period) => switch (period) {
  'month' => DateTime(day.year, day.month),
  'week' => DateTime(day.year, day.month, day.day - (day.weekday + 1) % 7),
  _ => day,
};

/// Today is inside, so the numbers still grow.
bool isRunning(DateTime day, String period, [DateTime? today]) =>
    startOfPeriod(day, period) == startOfPeriod(today ?? dhakaToday(), period);

const _monthsBn = [
  'জানুয়ারি', 'ফেব্রুয়ারি', 'মার্চ', 'এপ্রিল', 'মে', 'জুন', //
  'জুলাই', 'আগস্ট', 'সেপ্টেম্বর', 'অক্টোবর', 'নভেম্বর', 'ডিসেম্বর',
];
const _monthsEn = [
  'January', 'February', 'March', 'April', 'May', 'June', //
  'July', 'August', 'September', 'October', 'November', 'December',
];
const _daysBn = [
  'সোমবার', 'মঙ্গলবার', 'বুধবার', 'বৃহস্পতিবার', //
  'শুক্রবার', 'শনিবার', 'রবিবার',
];
const _daysEn = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', //
  'Friday', 'Saturday', 'Sunday',
];

/// The report in one language, with the web's words.
class ActivityText {
  const ActivityText({required this.bangla});

  final bool bangla;

  String pick(String bn, String en) => bangla ? bn : en;

  String of((String, String)? words) =>
      words == null ? '' : pick(words.$1, words.$2);

  /// 1,234,567 or ১২,৩৪,৫৬৭
  String number(int value) {
    final digits = '${value.abs()}';
    final out = StringBuffer(value < 0 ? '-' : '');
    for (var i = 0; i < digits.length; i++) {
      final left = digits.length - i;
      final comma = bangla
          ? left == 3 || (left > 3 && left.isOdd)
          : left % 3 == 0;
      if (i > 0 && comma) out.write(',');
      out.write(bangla ? '০১২৩৪৫৬৭৮৯'[int.parse(digits[i])] : digits[i]);
    }
    return '$out';
  }

  String _plain(int value) => '$value'
      .split('')
      .map((d) => bangla ? '০১২৩৪৫৬৭৮৯'[int.parse(d)] : d)
      .join();

  String _month(DateTime d) => (bangla ? _monthsBn : _monthsEn)[d.month - 1];

  /// "December 2026"
  String monthOf(DateTime d) => '${_month(d)} ${_plain(d.year)}';

  /// "30 Dec"
  String shortDay(DateTime d) =>
      '${_plain(d.day)} ${bangla ? _month(d) : _month(d).substring(0, 3)}';

  /// "Wednesday, 30 December"
  String longDay(DateTime d) =>
      '${(bangla ? _daysBn : _daysEn)[d.weekday - 1]}, '
      '${_plain(d.day)} ${_month(d)}';

  /// "30 Dec, 2:05 PM" in Bangladesh.
  String time(DateTime? value) {
    if (value == null) return '—';
    final d = toDhaka(value);
    final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final minute = '${d.minute < 10 ? _plain(0) : ''}${_plain(d.minute)}';
    return '${shortDay(d)}, ${_plain(hour)}:$minute ${d.hour < 12 ? 'AM' : 'PM'}';
  }

  String periodTitle(ActivityReport report) {
    if (report.from == null) return '';
    final from = toDhaka(report.from!);
    switch (report.period) {
      case 'month':
        return monthOf(from);
      case 'week':
        final end = toDhaka(report.periodEnd ?? report.from!);
        return '${shortDay(from)} – ${shortDay(end)} ${_plain(end.year)}';
      default:
        return '${longDay(from)} ${_plain(from.year)}';
    }
  }

  /// "the day before", for the period before the one that is shown.
  String before(String period) => switch (period) {
    'week' => pick('আগের সপ্তাহ', 'Week before'),
    'month' => pick('আগের মাস', 'Month before'),
    _ => pick('আগের দিন', 'Day before'),
  };

  String type(String type, {bool many = false}) {
    final words = activityTypes[type];
    if (words == null) return type;
    return bangla ? words.$1 : (many ? words.$3 : words.$2);
  }

  String name(String key) => activityNames.containsKey(key)
      ? of(activityNames[key])
      : key.replaceAll('_', ' ');

  /// "10 dropshippers, 5 marketers and 3 suppliers"
  String who(ActivityLine line, {bool events = false}) {
    final parts = <String>[];
    for (final type in activityTypes.keys) {
      if (type == 'guest') continue;
      final count = line.byType[type];
      final n = (events ? count?.events : count?.users) ?? 0;
      if (n == 0) continue;
      final label = this.type(type, many: events || n != 1);
      parts.add(
        events
            ? '$label ${number(n)}'
            : pick('${number(n)} জন $label', '${number(n)} $label'),
      );
    }
    final guests = line.byType['guest']?.events ?? 0;
    if (guests > 0) {
      final n = number(guests);
      parts.add(
        events
            ? pick('লগইন ছাড়া $n বার', '$n times without login')
            : pick(
                'লগইন ছাড়া $n জন ভিজিটর',
                '$n ${guests == 1 ? 'visitor' : 'visitors'} without login',
              ),
      );
    }
    if (parts.isEmpty) return pick('০ জন', '0 users');
    if (parts.length == 1) return parts.single;
    final last = parts.removeLast();
    return '${parts.join(', ')} ${pick('ও', 'and')} $last';
  }

  static final _choice = RegExp(r'\[([^|\]]*)\|([^\]]*)\]');

  /// One sentence about one activity.
  String sentence(ActivityLine line) {
    if (!activitySentences.containsKey(line.key)) {
      return '${name(line.key)}: ${number(line.events)}';
    }
    var text = of(activitySentences[line.key]);
    if (line.events == 0) text = text.replaceAll(' ({whoEvents})', '');
    return text
        .replaceAllMapped(_choice, (m) => m[line.events == 1 ? 1 : 2]!)
        .replaceAll('{whoEvents}', who(line, events: true))
        .replaceAll('{who}', who(line))
        .replaceAll('{people}', number(line.users))
        .replaceAll('{n}', number(line.events));
  }

  /// The whole report as text, to paste somewhere.
  String plainReport(ActivityReport report, {required bool hideZero}) {
    final out = [
      'ResellerBrain — ${pick('অ্যাক্টিভিটি রিপোর্ট', 'Activity report')}',
      periodTitle(report),
      '${pick('মোট পয়েন্ট', 'Total points')}: ${number(report.points)}',
    ];
    for (final MapEntry(key: section, value: title)
        in activitySections.entries) {
      final lines = report.lines.where(
        (l) => l.section == section && (!hideZero || l.events > 0),
      );
      if (lines.isEmpty) continue;
      out.addAll([
        '',
        '${of(title)}:',
        for (final l in lines) '- ${sentence(l)}',
      ]);
    }
    return out.join('\n');
  }

  /// "20% above the average", or empty when there is nothing to compare.
  String againstAverage(int points, int average) {
    if (average == 0) return '';
    final diff = ((points - average) / average * 100).round();
    if (diff == 0) return pick('গড়ের সমান', 'same as the average');
    final n = number(diff.abs());
    return pick(
      'গড়ের চেয়ে $n% ${diff > 0 ? 'বেশি' : 'কম'}',
      '$n% ${diff > 0 ? 'above' : 'below'} the average',
    );
  }
}

// ---------- smart summary ----------

enum ActivityMood { good, bad, plain }

/// Percent of change, or null when the old number is too small to say much.
int? changePercent(int now, int before) =>
    before < 5 ? null : ((now - before) / before * 100).round();

/// The few things worth knowing first. A period that is still running is
/// never called worse than the full one before it.
List<(ActivityMood, String)> activitySummary(
  ActivityReport now,
  ActivityReport before,
  ActivityText t, {
  required bool running,
}) {
  final out = <(ActivityMood, String)>[];
  final was = t.before(now.period);
  final a = t.number(now.points), b = t.number(before.points);
  final change = changePercent(now.points, before.points);
  if (running) {
    final ahead = now.points > before.points;
    out.add((
      ahead ? ActivityMood.good : ActivityMood.plain,
      t.pick(
        'এখন পর্যন্ত $a পয়েন্ট, $was পুরোটায় ছিল $b${ahead ? '। ইতিমধ্যে এগিয়ে!' : ''}',
        '$a points so far, the ${was.toLowerCase()} had $b in full${ahead ? '. Already ahead!' : ''}',
      ),
    ));
  } else {
    final n = t.number((change ?? 0).abs());
    out.add((
      change == null || change == 0
          ? ActivityMood.plain
          : change > 0
          ? ActivityMood.good
          : ActivityMood.bad,
      change == null || change == 0
          ? t.pick(
              'মোট $a পয়েন্ট, $was ছিল $b',
              '$a points, the ${was.toLowerCase()} had $b',
            )
          : t.pick(
              'মোট $a পয়েন্ট, $was-এর চেয়ে $n% ${change > 0 ? 'বেশি' : 'কম'}',
              '$a points, $n% ${change > 0 ? 'more' : 'less'} than the ${was.toLowerCase()}',
            ),
    ));
  }

  final moves = <(ActivityLine, int, int)>[
    for (final line in now.lines)
      if (activityNames.containsKey(line.key))
        if (before.line(line.key)?.events case final old?)
          if (changePercent(line.events, old) case final c?) (line, old, c),
  ]..sort((x, y) => y.$3.compareTo(x.$3));
  String move((ActivityLine, int, int) m) =>
      '${t.name(m.$1.key)}: ${t.number(m.$2)} → ${t.number(m.$1.events)}';
  final up = moves.where((m) => m.$3 >= 10).take(2).map(move);
  if (up.isNotEmpty) {
    out.add((
      ActivityMood.good,
      '${t.pick('বেড়েছে', 'Went up')}: ${up.join(', ')}',
    ));
  }
  if (!running) {
    final down = moves.reversed.where((m) => m.$3 <= -10).take(2).map(move);
    if (down.isNotEmpty) {
      out.add((
        ActivityMood.bad,
        '${t.pick('কমেছে', 'Went down')}: ${down.join(', ')}',
      ));
    }
  }
  return out;
}
