import 'package:url_launcher/url_launcher.dart';

import '../modules/admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;

/// ResellerBrain's website and channels.
class SiteLinks {
  static const site = 'https://resellerbrain.com';
  static const facebook = 'https://www.facebook.com/resellerbrain';
  static const youtube = 'https://www.youtube.com/@ResellerBrain';
  static const supportNumber = '01941606310';

  static Uri whatsApp(String text) =>
      Uri.https('wa.me', '/88$supportNumber', {'text': text});

  static Future<void> openWhatsApp(String text) => open(whatsApp(text));

  /// A page of the website, e.g. `/privacy-policy`.
  static Future<void> openSite(String path) => open(Uri.parse('$site$path'));

  static Future<void> open(Uri uri) =>
      _open(uri, LaunchMode.externalApplication);

  /// A browser over the app: closing it comes back here. For logins of others,
  /// which must not open in another app.
  static Future<void> openOver(Uri uri) =>
      _open(uri, LaunchMode.inAppBrowserView);

  static Future<void> _open(Uri uri, LaunchMode mode) async {
    try {
      if (await launchUrl(uri, mode: mode)) return;
    } catch (_) {
      // Same message below.
    }
    showLeadSnack('লিংকটি খোলা যায়নি। আবার চেষ্টা করুন।', error: true);
  }
}
