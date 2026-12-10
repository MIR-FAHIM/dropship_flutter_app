import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../api_providers/api_manager.dart';
import '../model/app_update_model.dart';
import '../repository/app_update_repository.dart';
import '../view/app_update_dialog.dart';

/// Checks the API for a newer app build at startup and on resume, and shows
/// an optional or forced update dialog. Any failure is ignored so the app
/// is never blocked by the check itself.
class AppUpdateService extends GetxService with WidgetsBindingObserver {
  AppUpdateService({AppUpdateRepository? repository})
    : _repository = repository ?? AppUpdateRepository(APIManager());

  final AppUpdateRepository _repository;
  final _box = GetStorage();

  static const _skippedBuildKey = 'app_update_skipped_build';
  static const _resumeInterval = Duration(hours: 3);

  DateTime? _lastCheck;
  bool _checking = false;
  bool _dialogOpen = false;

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
    final last = _lastCheck;
    if (last == null || DateTime.now().difference(last) >= _resumeInterval) {
      unawaited(checkForUpdate());
    }
  }

  Future<void> checkForUpdate() async {
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) return;
    if (_checking || _dialogOpen) return;
    _checking = true;
    try {
      final info = await PackageInfo.fromPlatform();
      final build = int.tryParse(info.buildNumber) ?? 0;
      final response = await _repository
          .check(platform: Platform.isIOS ? 'ios' : 'android', build: build)
          .timeout(const Duration(seconds: 10));
      _lastCheck = DateTime.now();
      final update = AppUpdateModel.fromResponse(response);
      if (update.type == AppUpdateType.none) return;
      if (!update.isForce &&
          _box.read(_skippedBuildKey) == update.latestBuild) {
        return;
      }
      await _show(update, info.version);
    } catch (error) {
      Get.log('App update check skipped: $error');
    } finally {
      _checking = false;
    }
  }

  Future<void> _show(AppUpdateModel update, String currentVersion) async {
    _dialogOpen = true;
    try {
      final later = await Get.dialog<bool>(
        AppUpdateDialog(update: update, currentVersion: currentVersion),
        barrierDismissible: !update.isForce,
      );
      if (later == true && !update.isForce) {
        await _box.write(_skippedBuildKey, update.latestBuild);
      }
    } finally {
      _dialogOpen = false;
    }
  }
}
