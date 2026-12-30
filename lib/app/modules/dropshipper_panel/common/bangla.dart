/// 1234 → ১২৩৪ (any text; only digits change).
String banglaDigits(Object? value) => '${value ?? 0}'.replaceAllMapped(
  RegExp(r'\d'),
  (m) => '০১২৩৪৫৬৭৮৯'[int.parse(m[0]!)],
);

/// 123456 → 1,23,456
String groupDigits(num value) {
  final text = value.round().abs().toString();
  if (text.length <= 3) return '${value < 0 ? '-' : ''}$text';
  final head = text
      .substring(0, text.length - 3)
      .replaceAllMapped(RegExp(r'(\d)(?=(\d\d)+$)'), (m) => '${m[1]},');
  return '${value < 0 ? '-' : ''}$head,${text.substring(text.length - 3)}';
}

/// 123456 → ১,২৩,৪৫৬
String banglaNumber(num value) => banglaDigits(groupDigits(value));

/// 1500 → ৳১,৫০০
String banglaTaka(num value) => '৳${banglaNumber(value)}';

num asNumber(dynamic value) =>
    value is num ? value : num.tryParse('$value') ?? 0;

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// 29 Dec 2026, 4:05 PM in the phone's time. Empty when it is not a date.
String shortDateTime(dynamic value, {bool year = true}) {
  final date = DateTime.tryParse('${value ?? ''}')?.toLocal();
  if (date == null) return '';
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = '${date.minute}'.padLeft(2, '0');
  return '${date.day} ${_months[date.month - 1]}${year ? ' ${date.year}' : ''}'
      ', $hour:$minute ${date.hour < 12 ? 'AM' : 'PM'}';
}

/// ০১৭ → 017 (only digits change).
String latinDigits(String text) => text.replaceAllMapped(
  RegExp('[০-৯]'),
  (m) => '${m[0]!.codeUnitAt(0) - '০'.codeUnitAt(0)}',
);

/// The amount typed in a box ("১,৫০০", "৳99.5"), or null when it is not one.
num? typedTaka(String text) {
  final clean = latinDigits(text).replaceAll(RegExp(r'[,\s৳]'), '');
  return RegExp(r'^\d{1,9}(\.\d{1,2})?$').hasMatch(clean)
      ? num.parse(clean)
      : null;
}

const _banglaMonths = [
  'জানু', 'ফেব্রু', 'মার্চ', 'এপ্রিল', 'মে', 'জুন', //
  'জুলাই', 'আগস্ট', 'সেপ্টে', 'অক্টো', 'নভে', 'ডিসে',
];

/// ২৯ ডিসে ২০২৬ in the phone's time. Empty when it is not a date.
String banglaDate(dynamic value) {
  final date = DateTime.tryParse('${value ?? ''}')?.toLocal();
  return date == null
      ? ''
      : banglaDigits(
          '${date.day} ${_banglaMonths[date.month - 1]} ${date.year}',
        );
}

/// ২৯ ডিসে ২০২৬, ৪:০৫ PM in the phone's time. Empty when it is not a date.
String banglaDateTime(dynamic value) {
  final time = shortDateTime(value);
  return time.isEmpty
      ? ''
      : '${banglaDate(value)}, ${banglaDigits(time.split(', ').last)}';
}
