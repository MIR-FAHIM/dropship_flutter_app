import 'dart:async';
import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart' show Color;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

import 'auth_service.dart';
import 'outside_link_service.dart';

/// Push messages: shows them while the app is open (Android does it when the
/// app is closed) and opens the right page when one is tapped.
class FireBaseMessagingService extends GetxService {
  final _auth = Get.find<AuthService>();
  final _links = Get.find<OutsideLinkService>();
  final _phone = FlutterLocalNotificationsPlugin();

  /// The same id and icon are in AndroidManifest.xml, for the closed app.
  static const _channel = AndroidNotificationChannel(
    'resellerbrain',
    'Orders and news',
    importance: Importance.high,
  );
  static const _icon = 'notification_icon';

  static Future<void> _forgetting = Future.value();

  /// This phone's address for push messages. A new login must not get the
  /// address that is being removed for the last one.
  static Future<String?> token() async {
    await _forgetting;
    return FirebaseMessaging.instance.getToken();
  }

  Future<FireBaseMessagingService> init() async {
    // After logout this phone must not get that account's messages. Also at
    // start, for a logout without internet.
    if (!_auth.isAuth) _forgetToken();
    var signedIn = _auth.isAuth;
    ever(_auth.currentUser, (_) {
      if (signedIn && !_auth.isAuth) _forgetToken();
      signedIn = _auth.isAuth;
    });

    FirebaseMessaging.onMessage.listen(_arrived);
    FirebaseMessaging.onMessageOpenedApp.listen(
      (message) => _links.openPush(message.data),
    );
    await _attempt('ask', () => FirebaseMessaging.instance.requestPermission());
    await _attempt('first message', () async {
      final message = await FirebaseMessaging.instance.getInitialMessage();
      if (message != null) _links.openPush(message.data);
    });
    if (GetPlatform.isAndroid) await _attempt('show', _prepareToShow);
    return this;
  }

  /// Without push messages the app still works.
  static Future<void> _attempt(String what, Future<void> Function() run) async {
    try {
      await run();
    } catch (error) {
      Get.log('Push messages, $what: ${error.runtimeType}');
    }
  }

  static void _forgetToken() => _forgetting = _attempt(
    'forget',
    () => FirebaseMessaging.instance.deleteToken().timeout(
      const Duration(seconds: 5),
    ),
  );

  Future<void> _prepareToShow() async {
    await _phone.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings(_icon),
      ),
      onDidReceiveNotificationResponse: (tap) => _tapped(tap.payload),
    );
    await _phone
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);
    // Shown while the app was open, tapped after it was closed.
    final launch = await _phone.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _tapped(launch!.notificationResponse?.payload);
    }
  }

  void _tapped(String? payload) {
    try {
      final data = jsonDecode(payload ?? '');
      if (data is Map<String, dynamic>) _links.openPush(data);
    } on FormatException {
      // Nothing to open.
    }
  }

  Future<void> _arrived(RemoteMessage message) async {
    _links.pushArrived();
    final text = message.notification;
    if (text == null || !GetPlatform.isAndroid) return;
    await _attempt(
      'show',
      () => _phone.show(
        message.messageId.hashCode & 0x7fffffff,
        text.title,
        text.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            importance: Importance.high,
            priority: Priority.high,
            color: const Color(0xFF0F9F8E),
            largeIcon: const DrawableResourceAndroidBitmap('notification_logo'),
            styleInformation: BigTextStyleInformation(text.body ?? ''),
          ),
        ),
        payload: jsonEncode(message.data),
      ),
    );
  }
}
