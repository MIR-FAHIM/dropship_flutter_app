import 'package:in_app_update/in_app_update.dart';

enum PlayUpdateResult { done, cancelled, failed }

/// Google Play's own update screen. It only answers for an app that was
/// installed from the Play Store; everywhere else Google reports an error.
class PlayStoreUpdater {
  const PlayStoreUpdater();

  /// The newer build waiting in the Play Store, or null.
  Future<int?> availableBuild() async {
    try {
      final info = await InAppUpdate.checkForUpdate();
      return info.updateAvailability == UpdateAvailability.updateAvailable &&
              info.immediateUpdateAllowed
          ? info.availableVersionCode
          : null;
    } catch (_) {
      return null;
    }
  }

  /// Google downloads, installs and restarts the app.
  Future<PlayUpdateResult> update() async {
    try {
      return switch (await InAppUpdate.performImmediateUpdate()) {
        AppUpdateResult.success => PlayUpdateResult.done,
        AppUpdateResult.userDeniedUpdate => PlayUpdateResult.cancelled,
        AppUpdateResult.inAppUpdateFailed => PlayUpdateResult.failed,
      };
    } catch (_) {
      return PlayUpdateResult.failed;
    }
  }

  /// Continues an update that was left halfway.
  Future<void> resume() async {
    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.updateAvailability ==
          UpdateAvailability.developerTriggeredUpdateInProgress) {
        await InAppUpdate.performImmediateUpdate();
      }
    } catch (_) {
      // Not from the Play Store, or nothing to continue.
    }
  }
}
