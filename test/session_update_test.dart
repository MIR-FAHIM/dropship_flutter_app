import 'package:dropship_flutter_app/app/api_providers/api_manager.dart';
import 'package:dropship_flutter_app/app/api_providers/custom_exceptions.dart';
import 'package:dropship_flutter_app/app/modules/admin_panel/lead_admin/repository/lead_admin_repository.dart';
import 'package:dropship_flutter_app/app/modules/app_update/service/app_update_service.dart';
import 'package:dropship_flutter_app/app/modules/app_update/service/play_store_updater.dart';
import 'package:dropship_flutter_app/app/modules/app_update/view/app_update_dialog.dart';
import 'package:dropship_flutter_app/app/routes/app_pages.dart';
import 'package:dropship_flutter_app/app/services/auth_service.dart';
import 'package:dropship_flutter_app/app/services/session_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import 'dropshipper_test_app.dart';

void main() {
  setUpAll(setUpDevice);

  AuthService auth() => Get.find<AuthService>();
  AppUpdateService updates() => Get.find<AppUpdateService>();
  void published(
    FakeApi api,
    String type, {
    String url = 'https://store.test/app',
  }) => api.answers['GET app-version/check'] = (
    200,
    FakeApi.data({
      'update_type': type,
      'latest_build': 9,
      'latest_version': '1.2.0',
      'release_notes': 'Faster',
      'store_url': url,
    }),
  );
  const dead = (401, {'message': 'Invalid or expired API token'});
  const inactive = {'id': 9, 'name': 'Rahim Test', 'banned': 1};
  Future<void> splash(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 2));
    await settle(tester);
  }

  group('login state', () {
    appTest(
      'app start with a good token opens the panel',
      (tester, api) async {
        await splash(tester);
        expect(Get.currentRoute, Routes.ROOT_DROPSHIPPER);
      },
      route: Routes.SPLASHSCREEN,
      session: FakeApi.user,
    );

    appTest(
      'app start with a dead token: login page with the reason, and the update is still checked',
      (tester, api) async {
        await splash(tester);
        expect(Get.currentRoute, Routes.LOGIN);
        expect(find.text(AuthService.expiredNotice), findsOneWidget);
        expect(auth().isAuth, isFalse);
        expect(api.count('GET app-version/check'), 1);
      },
      route: Routes.SPLASHSCREEN,
      session: FakeApi.user,
      prepare: (api) => api.answers['GET users/details/9'] = dead,
    );

    appTest(
      'app start with an inactive account signs out',
      (tester, api) async {
        await splash(tester);
        expect(Get.currentRoute, Routes.LOGIN);
        expect(find.text(AuthService.blockedNotice), findsOneWidget);
      },
      route: Routes.SPLASHSCREEN,
      session: FakeApi.user,
      prepare: (api) =>
          api.answers['GET users/details/9'] = (200, FakeApi.data(inactive)),
    );

    appTest(
      'app start with a server problem keeps the user signed in',
      (tester, api) async {
        await splash(tester);
        expect(Get.currentRoute, Routes.ROOT_DROPSHIPPER);
        expect(auth().isAuth, isTrue);
      },
      route: Routes.SPLASHSCREEN,
      session: FakeApi.user,
      prepare: (api) => api.answers['GET users/details/9'] = (
        500,
        {'message': 'Server error'},
      ),
    );

    appTest(
      'made inactive while the app is open: signed out when the app is opened again',
      (tester, api) async {
        api.answers['GET users/details/9'] = (200, FakeApi.data(inactive));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 5)),
        );
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await settle(tester);
        expect(
          Get.currentRoute,
          Routes.ROOT_DROPSHIPPER,
          reason: 'asked less than a minute ago',
        );
        await Get.find<SessionService>().check(force: true);
        await settle(tester);
        expect(find.text(AuthService.blockedNotice), findsOneWidget);
      },
      route: Routes.ROOT_DROPSHIPPER,
      session: FakeApi.user,
    );

    appTest(
      'a late answer to an older login does not sign the new one out',
      (tester, api) async {
        final late = await APIManager.endDeadSession(
          http.Response('{"message":"Unauthenticated"}', 401),
          'old-token',
        );
        expect(late, isTrue);
        expect(auth().isAuth, isTrue);
      },
      route: Routes.ROOT_DROPSHIPPER,
      session: FakeApi.user,
    );

    appTest(
      'admin screens that send requests themselves sign out too',
      (tester, api) async {
        api.answers['GET leads/stats'] = dead;
        Object? problem;
        try {
          await LeadAdminRepository().getStats(auth().currentUser.value.token!);
        } catch (error) {
          problem = error;
        }
        expect(problem, isA<SessionExpiredException>());
        expect(auth().isAuth, isFalse);
      },
      route: Routes.ROOT_DROPSHIPPER,
      session: FakeApi.user,
    );
  });

  group('app update', () {
    appTest('no newer app: nothing is shown', (tester, api) async {
      expect(await updates().checkForUpdate(), AppUpdateCheck.upToDate);
      await settle(tester);
      expect(find.byType(AppUpdateDialog), findsNothing);
      expect(api.bodies['GET app-version/check'], {
        'platform': 'android',
        'build': '3',
      });
    });

    appTest('optional: Later hides that build, a manual check shows it again', (
      tester,
      api,
    ) async {
      published(api, 'optional');
      await updates().checkForUpdate();
      await settle(tester);
      await tester.tap(find.text('Later'));
      await settle(tester);
      await updates().checkForUpdate();
      await settle(tester);
      expect(find.byType(AppUpdateDialog), findsNothing);
      await updates().checkForUpdate(manual: true);
      await settle(tester);
      await tester.tap(find.text('Update'));
      await settle(tester);
      expect(openedUrls, ['https://store.test/app']);
      expect(find.byType(AppUpdateDialog), findsNothing);
    });

    appTest(
      'forced: back does nothing and it survives a page change',
      (tester, api) async {
        published(api, 'force', url: '');
        await updates().checkForUpdate();
        await settle(tester);
        expect(find.text('Later'), findsNothing);
        await tester.binding.handlePopRoute();
        await settle(tester);
        expect(find.byType(AppUpdateDialog), findsOneWidget);
        Get.offAllNamed(Routes.ROOT_DROPSHIPPER);
        await settle(tester, 12);
        expect(find.byType(AppUpdateDialog), findsOneWidget);
        await tester.tap(find.text('Update'));
        await settle(tester);
        expect(
          openedUrls.single,
          'https://play.google.com/store/apps/details?id=rb',
        );
        expect(find.byType(AppUpdateDialog), findsOneWidget);
      },
      session: FakeApi.user,
    );

    appTest('Play Store has a newer build that no admin published', (
      tester,
      api,
    ) async {
      playStore.build = 4;
      await updates().checkForUpdate();
      await settle(tester);
      await tester.tap(find.text('Update'));
      await settle(tester);
      expect(playStore.opened, 1);
      expect(openedUrls, isEmpty);
    });

    appTest("Google's screen fails: the store page opens", (tester, api) async {
      playStore
        ..build = 9
        ..result = PlayUpdateResult.failed;
      published(api, 'optional');
      await updates().checkForUpdate();
      await settle(tester);
      await tester.tap(find.text('Update'));
      await settle(tester);
      expect(openedUrls, ['https://store.test/app']);
    });

    appTest('no answer is reported as failed, not as up to date', (
      tester,
      api,
    ) async {
      api.answers['GET app-version/check'] = (500, {'message': 'x'});
      expect(
        await updates().checkForUpdate(manual: true),
        AppUpdateCheck.failed,
      );
    });

    appTest('login page shows the version', (tester, api) async {
      expect(find.text('ResellerBrain v1.0.3 (3)'), findsOneWidget);
    });
  });
}
