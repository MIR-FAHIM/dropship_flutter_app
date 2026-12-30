import 'package:get/get.dart';

import '../../wa_template_admin/view/wa_template_send_sheet.dart';
import '../model/welcome_message.dart';

/// Opens the welcome message for one dropshipper, ready to send on WhatsApp.
/// Nothing is sent until the admin presses send there.
///
/// Uses the app's own context: the card that was tapped can be gone from the
/// list by the time the account is active.
Future<void> showWelcomeMessage({
  required int userId,
  required String name,
  required String phone,
  bool justActivated = false,
}) async {
  final context = Get.overlayContext ?? Get.context;
  if (context == null) return;
  await showWaTemplateSendSheet(
    context,
    targetType: 'user',
    targetId: userId,
    phone: phone,
    name: name,
    readyMessages: [justActivated ? welcomeMessage : welcomeAgainMessage],
  );
}
