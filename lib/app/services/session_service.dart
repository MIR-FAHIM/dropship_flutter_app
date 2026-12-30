import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../api_providers/json_api.dart';
import 'auth_service.dart';

/// Asks the API whether the stored login may still be used: at startup, when
/// the app is opened again, and when a dropshipper opens a page.
///
/// A dead token signs out inside [JsonApi]. The API keeps accepting the token of
/// an account that an admin has made inactive, so that is checked here.
class SessionService extends GetxService with WidgetsBindingObserver {
  SessionService({JsonApi api = const JsonApi()}) : _api = api;

  final JsonApi _api;
  final _auth = Get.find<AuthService>();

  static const _gap = Duration(minutes: 1);
  DateTime? _lastCheck;
  int? _userId;

  /// The signed-in account as the API has it, empty until the first answer.
  final user = <String, dynamic>{}.obs;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _userId = _auth.currentUser.value.id;
    ever(_auth.currentUser, (session) {
      if (session.id == _userId) return;
      _userId = session.id;
      _lastCheck = null;
      user.clear();
    });
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(check());
  }

  static bool isInactive(Map<String, dynamic> account) =>
      const {'1', 'true'}.contains('${account['banned']}');

  /// At most once a minute, unless [force]. No internet or a server problem
  /// keeps the user signed in.
  Future<void> check({bool force = false}) async {
    final session = _auth.currentUser.value;
    final id = session.id;
    if (!_auth.isAuth || id == null) return;
    final last = _lastCheck;
    final now = DateTime.now();
    if (!force && last != null && now.difference(last) < _gap) return;
    _lastCheck = now;

    final reply = await _api.send('GET', 'users/details/$id');
    // Signed out, or somebody else signed in, while we waited.
    if (_auth.currentUser.value.token != session.token) return;
    if (!reply.ok) return;
    if (isInactive(reply.dataMap)) {
      await _auth.handleSessionExpired(blocked: true);
    } else {
      user.value = reply.dataMap;
    }
  }
}
