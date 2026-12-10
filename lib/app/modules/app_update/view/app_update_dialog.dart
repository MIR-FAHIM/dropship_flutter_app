import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../common/Color.dart';
import '../model/app_update_model.dart';

/// Pops `true` when the user picks "Later". A forced update cannot be
/// dismissed: back is blocked and only "Update" is offered.
class AppUpdateDialog extends StatelessWidget {
  const AppUpdateDialog({
    super.key,
    required this.update,
    required this.currentVersion,
  });

  final AppUpdateModel update;
  final String currentVersion;

  @override
  Widget build(BuildContext context) {
    final title = update.title.isNotEmpty
        ? update.title
        : update.isForce
        ? 'Update required'
        : 'Update available';
    return PopScope(
      canPop: !update.isForce,
      child: AlertDialog(
        backgroundColor: AppColors.secondbackgroundColor,
        icon: Icon(
          Icons.system_update_outlined,
          size: 40,
          color: AppColors.primaryColor,
        ),
        title: Text(title, style: TextStyle(color: AppColors.homeTextColor1)),
        content: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * .5,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  update.isForce
                      ? 'This version is no longer supported. Please update to continue.'
                      : 'A new version of the app is ready.',
                  style: TextStyle(color: AppColors.homeTextColor2),
                ),
                const SizedBox(height: 8),
                Text(
                  [
                    if (currentVersion.isNotEmpty) 'Current $currentVersion',
                    if (update.latestVersion.isNotEmpty)
                      'Latest ${update.latestVersion}',
                  ].join(' → '),
                  style: TextStyle(
                    color: AppColors.homeTextColor3,
                    fontSize: 12,
                  ),
                ),
                if (update.releaseNotes.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    "What's new",
                    style: TextStyle(
                      color: AppColors.homeTextColor1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    update.releaseNotes,
                    style: TextStyle(color: AppColors.homeTextColor2),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          if (!update.isForce)
            TextButton(
              onPressed: () => Get.back(result: true),
              child: const Text('Later'),
            ),
          FilledButton(
            onPressed: _openStore,
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  Future<void> _openStore() async {
    final uri = Uri.tryParse(update.storeUrl);
    var opened = false;
    if (uri != null) {
      try {
        opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {
        opened = false;
      }
    }
    if (!opened) {
      Get.snackbar('Could not open the store', update.storeUrl);
      return;
    }
    // A forced dialog stays up; the user comes back to it if they don't update.
    if (!update.isForce) Get.back(result: false);
  }
}
