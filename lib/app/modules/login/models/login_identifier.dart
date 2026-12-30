/// What was typed in "email or mobile number", as the login API wants it.
/// Accepts +880 / 880 / spaces / dashes / Bangla digits, same as the website.
class LoginIdentifier {
  const LoginIdentifier._(this.key, this.value);

  /// `email` or `phone`.
  final String key;
  final String value;

  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final _phone = RegExp(r'^(?:00)?(?:880|88|0)?0?(1[3-9]\d{8})$');
  static const _banglaDigits = '০১২৩৪৫৬৭৮৯';

  static bool isEmail(String text) => _email.hasMatch(text);

  /// Null when it is neither an email nor a Bangladeshi mobile number.
  static LoginIdentifier? parse(String input) {
    final text = input.trim();
    if (text.contains('@')) {
      return isEmail(text) ? LoginIdentifier._('email', text) : null;
    }
    final digits = text
        .replaceAllMapped(
          RegExp('[০-৯]'),
          (m) => '${_banglaDigits.indexOf(m[0]!)}',
        )
        .replaceAll(RegExp(r'[\s\-().+]'), '');
    final match = _phone.firstMatch(digits);
    return match == null ? null : LoginIdentifier._('phone', '0${match[1]}');
  }
}
