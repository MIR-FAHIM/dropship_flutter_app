/// A finished message for one person, shown in the WhatsApp sheet in place of
/// the saved templates.
class WaReadyMessage {
  const WaReadyMessage({
    required this.title,
    required this.subtitle,
    required this.body,
    this.password = '',
  });

  final String title;
  final String subtitle;
  final String body;

  /// The password inside [body]. It is never saved in the message history.
  final String password;

  static final _passwordLine = RegExp(r'(পাসওয়ার্ড:)[^\n]*');
  static final _emptyPassword = RegExp(r'পাসওয়ার্ড:[ \t]*(\n|$)');

  static bool needsPassword(String text) => _emptyPassword.hasMatch(text);

  /// [text] as it goes to the message history, without the password.
  String withoutPassword(String text) {
    final masked = text.replaceAllMapped(_passwordLine, (m) => '${m[1]} ••••');
    return password.isEmpty ? masked : masked.replaceAll(password, '••••');
  }
}
