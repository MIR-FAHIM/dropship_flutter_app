import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'app/api_providers/api_manager.dart';
import 'app/modules/app_update/service/app_update_service.dart';
import 'app/routes/app_pages.dart';
import 'app/services/auth_service.dart';
import 'app/services/firebase_messaging_service.dart';
import 'app/services/location_service.dart';
import 'app/services/outside_link_service.dart';
import 'app/services/session_service.dart';
import 'app/services/settings_service.dart';
import 'app/services/translation_service.dart';

Future<void> _initializePlatformServices() async {
  if (!Get.isRegistered<LocationService>()) {
    Get.put<LocationService>(LocationService(), permanent: true);
  }

  try {
    await Firebase.initializeApp();
    await Get.putAsync<FireBaseMessagingService>(
      () => FireBaseMessagingService().init(),
    );
  } on FirebaseException catch (error) {
    Get.log('Firebase initialization skipped: ${error.code}');
  }
}

void _installErrorFallbacks() {
  final defaultOnError = FlutterError.onError;
  FlutterError.onError = (details) {
    Get.log('Flutter error: ${details.exceptionAsString()}', isError: true);
    defaultOnError?.call(details);
  };
  // Uncaught async errors (e.g. an unawaited API call) are logged instead of
  // taking the app down.
  PlatformDispatcher.instance.onError = (error, stack) {
    Get.log('Uncaught error: $error', isError: true);
    return true;
  };
  // A widget that throws while building shows this card instead of a blank
  // white (release) or red (debug) screen.
  ErrorWidget.builder = (details) => _FriendlyErrorWidget(details: details);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _installErrorFallbacks();
  await GetStorage.init();
  Get.put<TranslationService>(TranslationService(), permanent: true);
  Get.put<SettingsService>(SettingsService(), permanent: true);
  await Get.putAsync<AuthService>(() async => AuthService().init());
  APIManager.sessionExpiredHandler = () =>
      Get.find<AuthService>().handleSessionExpired();
  APIManager.blockedAccountHandler = () =>
      Get.find<AuthService>().handleSessionExpired(blocked: true);
  Get.put<OutsideLinkService>(
    OutsideLinkService(links: AppLinks().uriLinkStream),
    permanent: true,
  );
  Get.put<SessionService>(SessionService(), permanent: true);
  Get.put<AppUpdateService>(AppUpdateService(), permanent: true);
  runApp(const MyApp());
  unawaited(_initializePlatformServices());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final translationService = Get.find<TranslationService>();
    final settingsService = Get.find<SettingsService>();

    return GetMaterialApp(
      title: 'Dropship',
      debugShowCheckedModeBanner: false,
      defaultTransition: Transition.cupertino,
      initialRoute: AppPages.INITIAL,
      getPages: AppPages.routes,
      theme: settingsService.getLightTheme(),
      locale: settingsService.getLocale(),
      fallbackLocale: translationService.fallbackLocale,
      translations: _AppTranslations(),
      supportedLocales: translationService.supportedLocales(),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
    );
  }
}

class _FriendlyErrorWidget extends StatelessWidget {
  const _FriendlyErrorWidget({required this.details});

  final FlutterErrorDetails details;

  @override
  Widget build(BuildContext context) {
    // May be built outside MaterialApp, so bring its own text direction and
    // material surface.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Material(
        color: const Color(0xFF0C131E),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: Color(0xFFFFB74D),
                  size: 40,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Something went wrong showing this screen.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (kDebugMode) ...[
                  const SizedBox(height: 8),
                  Text(
                    details.exceptionAsString(),
                    textAlign: TextAlign.center,
                    maxLines: 6,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                ],
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    OutlinedButton(
                      onPressed: () => Get.offAllNamed(Routes.SPLASHSCREEN),
                      child: const Text('Restart'),
                    ),
                    FilledButton(
                      onPressed: () => Get.isRegistered<AuthService>()
                          ? Get.find<AuthService>().signOut()
                          : Get.offAllNamed(Routes.LOGIN),
                      child: const Text('Log out'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => const {
    'en_US': <String, String>{},
    'bn_BD': <String, String>{},
  };
}
