import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

/// Asks again every 30 seconds while a page is open and the app is in front.
class PagePoller {
  PagePoller(RxString path, this._isOpen, this._refresh) {
    _follow = ever(path, _opened);
    _opened(path.value);
  }

  final bool Function(String path) _isOpen;
  final Future<void> Function() _refresh;
  late final Worker _follow;
  Timer? _timer;

  void _opened(String path) {
    if (!_isOpen(path)) {
      _timer?.cancel();
      _timer = null;
      return;
    }
    _timer ??= Timer.periodic(const Duration(seconds: 30), (_) {
      final state = WidgetsBinding.instance.lifecycleState;
      if (state == null || state == AppLifecycleState.resumed) {
        unawaited(_refresh());
      }
    });
  }

  void dispose() {
    _follow.dispose();
    _timer?.cancel();
  }
}
