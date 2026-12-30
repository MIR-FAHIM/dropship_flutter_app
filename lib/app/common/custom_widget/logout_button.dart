import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/app_pages.dart';
import '../../services/auth_service.dart';

/// Asks for confirmation, then clears the session and opens the login screen.
/// [beforeLogout] runs after "Log out" is tapped, while the token still exists.
Future<void> confirmLogout({VoidCallback? beforeLogout}) async {
  final confirmed = await Get.dialog<bool>(
    // Not Get.back: that closes an open message instead of the question.
    Builder(
      builder: (context) => AlertDialog(
        title: Text('Log out?'.tr),
        content: Text('You will need to sign in again.'.tr),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'.tr),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Log out'.tr),
          ),
        ],
      ),
    ),
  );
  if (confirmed != true) return;
  beforeLogout?.call();
  await logoutNow();
}

/// Logs out immediately, without a confirmation dialog.
Future<void> logoutNow() async {
  if (Get.isRegistered<AuthService>()) {
    await Get.find<AuthService>().signOut();
  } else {
    Get.offAllNamed(Routes.LOGIN);
  }
}

/// App bar action that logs the user out.
class LogoutIconButton extends StatelessWidget {
  const LogoutIconButton({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Log out'.tr,
      icon: Icon(Icons.logout_rounded, color: color),
      onPressed: confirmLogout,
    );
  }
}

/// Simple panel page with a title bar and a logout action, used by panels
/// that do not have their own screens yet.
class PanelPlaceholderScaffold extends StatelessWidget {
  const PanelPlaceholderScaffold({
    super.key,
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: const [LogoutIconButton()]),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.dashboard_outlined, size: 48),
              const SizedBox(height: 12),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: confirmLogout,
                icon: const Icon(Icons.logout_rounded),
                label: Text('Log out'.tr),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
