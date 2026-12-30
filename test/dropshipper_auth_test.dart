import 'package:dropship_flutter_app/app/modules/login/controller/login_controller.dart';
import 'package:dropship_flutter_app/app/modules/login/models/login_identifier.dart';
import 'package:dropship_flutter_app/app/modules/register/controller/register_controller.dart';
import 'package:dropship_flutter_app/app/modules/root/controller/root_dropshipper_controller.dart';
import 'package:dropship_flutter_app/app/modules/root/views/root_dropshipper_view.dart';
import 'package:dropship_flutter_app/app/routes/app_pages.dart';
import 'package:dropship_flutter_app/app/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'dropshipper_test_app.dart';

void main() {
  setUpAll(setUpDevice);

  LoginController login() => Get.find<LoginController>();
  Future<void> signIn(
    WidgetTester tester,
    String who, [
    String password = 'secret',
  ]) async {
    login().identifierController.text = who;
    login().passwordController.text = password;
    login().agreedToPolicy.value = true;
    await tester.pump();
    await tester.tap(find.text('লগইন করুন').last);
    await settle(tester);
  }

  test('the login field takes an email or a Bangladesh mobile number', () {
    expect(LoginIdentifier.parse('A@example.test')?.key, 'email');
    for (final phone in ['01700000009', '+8801700000009', '01700-000009']) {
      expect(LoginIdentifier.parse(phone)?.key, 'phone', reason: phone);
    }
    for (final wrong in ['', 'rahim', '12345', 'a@b']) {
      expect(LoginIdentifier.parse(wrong), isNull, reason: wrong);
    }
  });

  appTest('a dropshipper signs in and lands on the root page', (
    tester,
    api,
  ) async {
    await signIn(tester, '01700000009');
    expect(
      api.bodies['POST auth/login'],
      containsPair('account_type', 'dropshipper'),
    );
    expect(api.bodies['POST auth/login'], containsPair('password', 'secret'));
    expect(find.byType(RootDropshipperView), findsOneWidget);
    expect(Get.find<AuthService>().currentUser.value.id, 9);
    expect(GetStorage().read('saved_identifier'), '01700000009');
    expect(GetStorage().read('dropshipper_password'), isNull);
  });

  appTest('no request before the policy is accepted or with a wrong number', (
    tester,
    api,
  ) async {
    login().identifierController.text = '01700000009';
    login().passwordController.text = 'x';
    await login().login();
    expect(api.count('POST auth/login'), 0);
    await signIn(tester, '123');
    expect(api.count('POST auth/login'), 0);
    expect(
      find.textContaining('সঠিক ইমেইল অথবা মোবাইল নম্বর দিন'),
      findsOneWidget,
    );
  });

  appTest(
    'wrong password shows the message and stores nothing',
    (tester, api) async {
      await signIn(tester, 'rahim@example.test');
      expect(find.textContaining('পাসওয়ার্ড ভুল হয়েছে'), findsOneWidget);
      expect(GetStorage().read('saved_identifier'), isNull);
      expect(Get.find<AuthService>().isAuth, isFalse);
    },
    prepare: (api) => api.answers['POST auth/login'] = (
      401,
      {'status': 'failed', 'message': 'Invalid credentials'},
    ),
  );

  appTest(
    'an account that is not active yet opens the activation sheet',
    (tester, api) async {
      await signIn(tester, 'rahim@example.test');
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(Get.currentRoute, isNot(Routes.ROOT_DROPSHIPPER));
    },
    prepare: (api) => api.answers['POST auth/login'] = (
      403,
      {
        'status': 'failed',
        'message': 'Please contact admin to activate your account',
      },
    ),
  );

  appTest(
    'an expired login comes back to the page that was open',
    (tester, api) async {
      final root = Get.find<RootDropshipperController>()..open('/app/order');
      await settle(tester);
      api.answers['GET users/getBalance/9'] = (
        401,
        {'message': 'Unauthenticated.'},
      );
      await root.loadBalance();
      await settle(tester);
      expect(find.text(AuthService.expiredNotice), findsOneWidget);
      expect(Get.find<AuthService>().isAuth, isFalse);
      api.answers.clear();
      await signIn(tester, '01700000009');
      expect(Get.find<RootDropshipperController>().path.value, '/app/order');
    },
    route: Routes.ROOT_DROPSHIPPER,
    session: FakeApi.user,
  );

  appTest(
    'a blocked account is signed out with its own message',
    (tester, api) async {
      api.answers['GET users/getBalance/9'] = (
        403,
        {
          'status': 'failed',
          'message': 'Your account is deactivated or banned',
        },
      );
      await Get.find<RootDropshipperController>().loadBalance();
      await settle(tester);
      expect(find.text(AuthService.blockedNotice), findsOneWidget);
    },
    route: Routes.ROOT_DROPSHIPPER,
    session: FakeApi.user,
  );

  appTest(
    'logout asks first, reports it, then the next person starts at Home',
    (tester, api) async {
      Get.find<RootDropshipperController>().open('/app/profile');
      await settle(tester);
      await tester.tap(find.text('লগ আউট'));
      await settle(tester);
      await tester.tap(find.text('Log out'));
      await settle(tester);
      expect(Get.currentRoute, Routes.LOGIN);
      final events =
          (api.bodies['POST activity/events'] as Map)['events'] as List;
      expect(events.last['e'], 'auth.logout');
      await signIn(tester, '01700000009');
      expect(
        Get.find<RootDropshipperController>().path.value,
        '/app/dashboard-new',
      );
    },
    route: Routes.ROOT_DROPSHIPPER,
    session: FakeApi.user,
  );

  appTest(
    'register sends the form and offers login with the email filled in',
    (tester, api) async {
      Get.toNamed(Routes.REGISTER);
      await settle(tester);
      final register = Get.find<RegisterController>();
      expect(await register.submit(), isFalse);
      expect(register.errors.keys, containsAll(['name', 'email', 'phone']));
      expect(api.count('POST dropshipper-register'), 0);

      register.name.text = 'Rahim Test';
      register.email.text = 'rahim@example.test';
      register.phone.text = '01700-000009';
      register.submit();
      await settle(tester);
      expect(api.bodies['POST dropshipper-register'], {
        'name': 'Rahim Test',
        'email': 'rahim@example.test',
        'phone': '01700000009',
      });
      register.goToLogin();
      await settle(tester);
      expect(Get.currentRoute, Routes.LOGIN);
      expect(login().identifierController.text, 'rahim@example.test');
    },
    prepare: (api) => api.answers['POST dropshipper-register'] = (
      201,
      FakeApi.data({'user': FakeApi.user, 'approved': true}),
    ),
  );

  appTest('forgot password: code, new password, back to login', (
    tester,
    api,
  ) async {
    login().identifierController.text = 'rahim@example.test';
    login().openForgotPassword();
    await settle(tester);
    final page = find.byType(Scaffold).last;
    expect(
      find.descendant(of: page, matching: find.text('rahim@example.test')),
      findsOneWidget,
    );
    await tester.tap(
      find.descendant(of: page, matching: find.byType(FilledButton)).first,
    );
    await settle(tester);
    expect(api.bodies['POST forgot-password'], {'email': 'rahim@example.test'});
    final fields = find.descendant(
      of: find.byType(Scaffold).last,
      matching: find.byType(EditableText),
    );
    expect(fields, findsNWidgets(3));
    await tester.enterText(fields.at(0), '123456');
    await tester.enterText(fields.at(1), 'newpass');
    await tester.enterText(fields.at(2), 'newpass');
    await tester.tap(
      find
          .descendant(
            of: find.byType(Scaffold).last,
            matching: find.byType(FilledButton),
          )
          .first,
    );
    await settle(tester);
    expect(api.bodies['POST reset-password'], {
      'email': 'rahim@example.test',
      'otp': '123456',
      'password': 'newpass',
      'password_confirmation': 'newpass',
    });
    expect(Get.currentRoute, Routes.LOGIN);
    expect(find.textContaining('Password reset successfully'), findsOneWidget);
  });
}
