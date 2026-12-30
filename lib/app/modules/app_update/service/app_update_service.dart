import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../api_providers/api_manager.dart';
import '../model/app_update_model.dart';
import '../repository/app_update_repository.dart';
import '../view/app_update_dialog.dart';
import 'play_store_updater.dart';

enum AppUpdateCheck { upToDate, available, failed }

/// Looks for a newer app in two places: the release an admin published in
/// "App Updates" (optional or forced) and the Play Store. Checked at startup,
/// when the app is opened again and from the profile page. A failed check never
/// blocks the app.
class AppUpdateService extends GetxService with WidgetsBindingObserver {
  AppUpdateService({
    AppUpdateRepository? repository,
    PlayStoreUpdater playStore = const PlayStoreUpdater(),
    String? platform,
  }) : _repository = repository ?? AppUpdateRepository(APIManager()),
       _playStore = playStore,
       _platform = platform ?? _thisPlatform;

  final AppUpdateRepository _repository;
  final PlayStoreUpdater _playStore;
  final String? _platform;
  final _box = GetStorage();

  static String? get _thisPlatform => kIsWeb
      ? null
      : Platform.isAndroid
      ? 'android'
      : Platform.isIOS
      ? 'ios'
      : null;

  static const _skippedBuildKey = 'app_update_skipped_build';
  static const _resumeInterval = Duration(hours: 3);

  DateTime? _lastCheck;
  bool _checking = false;
  bool _dialogOpen = false;
  bool _playUpdateStarted = false;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    if (_playUpdateStarted) unawaited(_playStore.resume());
    final last = _lastCheck;
    if (last == null || DateTime.now().difference(last) >= _resumeInterval) {
      unawaited(checkForUpdate());
    }
  }

  /// [manual]: the user asked, so an update they put off is shown again.
  Future<AppUpdateCheck> checkForUpdate({bool manual = false}) async {
    if (_platform == null) return AppUpdateCheck.upToDate;
    if (_checking || _dialogOpen) return AppUpdateCheck.available;
    _checking = true;
    try {
      final info = await PackageInfo.fromPlatform();
      final build = int.tryParse(info.buildNumber) ?? 0;
      final (published, playBuild) = await (
        _published(build),
        _platform == 'android'
            ? _playStore.availableBuild()
            : Future<int?>.value(),
      ).wait;
      if (published != null) _lastCheck = DateTime.now();

      final inPlayStore = playBuild != null && playBuild > build;
      final AppUpdateModel update;
      if (published != null && published.type != AppUpdateType.none) {
        update = published.withStoreUrl(_defaultStoreUrl(info.packageName));
      } else if (inPlayStore) {
        update = AppUpdateModel(
          type: AppUpdateType.optional,
          latestBuild: playBuild,
          storeUrl: _defaultStoreUrl(info.packageName),
        );
      } else {
        return published == null
            ? AppUpdateCheck.failed
            : AppUpdateCheck.upToDate;
      }
      if (update.storeUrl.isEmpty) return AppUpdateCheck.upToDate;

      if (manual ||
          update.isForce ||
          _box.read(_skippedBuildKey) != update.latestBuild) {
        unawaited(_show(update, info.version, inPlayStore: inPlayStore));
      }
      return AppUpdateCheck.available;
    } catch (error) {
      Get.log('App update check skipped: $error');
      return AppUpdateCheck.failed;
    } finally {
      _checking = false;
    }
  }

  /// Null when the API could not be asked.
  Future<AppUpdateModel?> _published(int build) async {
    try {
      final response = await _repository
          .check(platform: _platform!, build: build)
          .timeout(const Duration(seconds: 10));
      return AppUpdateModel.fromResponse(response);
    } catch (_) {
      return null;
    }
  }

  String _defaultStoreUrl(String package) => _platform == 'android'
      ? 'https://play.google.com/store/apps/details?id=$package'
      : '';

  Future<void> _show(
    AppUpdateModel update,
    String currentVersion, {
    required bool inPlayStore,
  }) async {
    if (_dialogOpen) return;
    _dialogOpen = true;
    try {
      bool? later;
      do {
        later = await Get.dialog<bool>(
          AppUpdateDialog(
            update: update,
            currentVersion: currentVersion,
            onUpdate: () => _update(update, inPlayStore: inPlayStore),
          ),
          barrierDismissible: !update.isForce,
        );
        // Signing in or out replaces every page, also this message. A forced
        // update comes back on the next page.
        if (update.isForce) {
          await Future<void>.delayed(const Duration(milliseconds: 500));
        }
      } while (update.isForce && Get.context != null);
      if (later == true) {
        await _box.write(_skippedBuildKey, update.latestBuild);
      }
    } catch (error) {
      Get.log('App update message closed: $error');
    } finally {
      _dialogOpen = false;
    }
  }

  /// False when neither Google's update screen nor the store page opened.
  Future<bool> _update(
    AppUpdateModel update, {
    required bool inPlayStore,
  }) async {
    if (inPlayStore) {
      _playUpdateStarted = true;
      if (await _playStore.update() != PlayUpdateResult.failed) return true;
    }
    final uri = Uri.tryParse(update.storeUrl);
    if (uri == null) return false;
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
