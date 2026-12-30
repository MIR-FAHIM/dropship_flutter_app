import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

/// Runs something when they come back to the app and a page is still open: the
/// other half of the work was done in a browser.
class OnReturn {
  OnReturn(
    RxString path,
    bool Function(String path) isOpen,
    Future<void> Function() refresh,
  ) : _listener = AppLifecycleListener(
        onShow: () {
          if (isOpen(path.value)) unawaited(refresh());
        },
      );

  final AppLifecycleListener _listener;

  void dispose() => _listener.dispose();
}
