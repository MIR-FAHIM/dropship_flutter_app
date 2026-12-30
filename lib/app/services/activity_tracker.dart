import 'dart:async';

import 'package:flutter/widgets.dart';

import '../api_providers/json_api.dart';

/// What the dropshipper opens and taps, for the admin report "Dropshipper
/// Activity". Same codes and rules as the website: events wait in memory and
/// go together every 10 seconds, at 20 events, or when the app is left.
class ActivityTracker with WidgetsBindingObserver {
  ActivityTracker({JsonApi api = const JsonApi()}) : _api = api {
    WidgetsBinding.instance.addObserver(this);
  }

  final JsonApi _api;

  static const _flushAt = 20;
  static const _samePageGap = Duration(minutes: 5);

  final _queue = <({Map<String, Object> event, DateTime at})>[];
  final _lastPageView = <String, DateTime>{};
  Timer? _timer;
  String _page = '/app/dashboard-new';

  void track(String code, {int? subjectId, String? value}) {
    _queue.add((
      event: {
        'e': code,
        'p': _page,
        if (subjectId != null && subjectId > 0) 's': subjectId,
        if (value != null && value.isNotEmpty)
          'v': value.characters.take(80).toString(),
      },
      at: DateTime.now(),
    ));
    if (_queue.length >= _flushAt) {
      flush();
    } else {
      _timer ??= Timer(const Duration(seconds: 10), flush);
    }
  }

  /// They contacted ResellerBrain. [channel]: whatsapp, call, email…
  void contact(String channel) => unawaited(
    _api.send(
      'POST',
      'activity/track',
      body: {'action': 'contact_click', 'channel': channel, 'page': _page},
    ),
  );

  /// One visit per page per 5 minutes. [path] is the website's address of it.
  void pageView(String path) {
    _page = path;
    final now = DateTime.now();
    final last = _lastPageView[path];
    if (last != null && now.difference(last) < _samePageGap) return;
    _lastPageView[path] = now;
    track(
      'page.view',
      subjectId: int.tryParse(
        RegExp(r'/(\d+)(?:/|$)').firstMatch(path)?.group(1) ?? '',
      ),
    );
  }

  void flush() {
    _timer?.cancel();
    _timer = null;
    if (_queue.isEmpty) return;
    final now = DateTime.now();
    final events = [
      for (final item in _queue)
        // a = how many ms ago it happened, so the server stores the real time
        {...item.event, 'a': now.difference(item.at).inMilliseconds},
    ];
    _queue.clear();
    // JsonApi never throws, and a lost event is not worth bothering anyone.
    unawaited(
      _api.send(
        'POST',
        'activity/events',
        body: {'device': 'app', 'events': events},
      ),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      flush();
    }
  }

  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
  }
}
