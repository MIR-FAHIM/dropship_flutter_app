import '../../common/bangla.dart';

/// 01XXXXXXXXX from any way of writing it (+880, spaces, Bangla digits).
String cleanBdPhone(String text) => latinDigits(
  text,
).replaceAll(RegExp(r'\D'), '').replaceFirst(RegExp('^880'), '0');

bool isBdPhone(String clean) => RegExp(r'^01[3-9]\d{8}$').hasMatch(clean);
