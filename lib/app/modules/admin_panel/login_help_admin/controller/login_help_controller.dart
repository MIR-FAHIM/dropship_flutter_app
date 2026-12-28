import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../services/auth_service.dart';
import '../model/login_help_model.dart';
import '../repository/login_help_repository.dart';

enum LoginHelpFilter {
  all('All'),
  waiting('Not messaged'),
  messaged('Messaged');

  const LoginHelpFilter(this.label);
  final String label;
}

/// Support → Login Help, the same list as the web tab. The status filter and
/// search run on the loaded list; the period is asked from the server.
class LoginHelpController extends GetxController {
  LoginHelpController({
    required LoginHelpRepository repository,
    required AuthService authService,
  }) : _repository = repository,
       _authService = authService;

  factory LoginHelpController.create() => LoginHelpController(
    repository: LoginHelpRepository(),
    authService: Get.find<AuthService>(),
  );

  static const periods = {
    1: 'Last 24 hours',
    7: 'Last 7 days',
    30: 'Last 30 days',
    90: 'Last 90 days',
  };

  final LoginHelpRepository _repository;
  final AuthService _authService;

  /// Which part of the support page is open: false = Tickets, true = Login Help.
  final isOpen = false.obs;

  final people = <LoginHelpPerson>[].obs;
  final total = 0.obs;
  final notMessaged = 0.obs;
  final days = 30.obs;
  final filter = LoginHelpFilter.all.obs;
  final search = ''.obs;
  final searchController = TextEditingController();
  final isLoading = false.obs;
  final errorMessage = RxnString();

  // Only the answer to the newest request is shown (the period can be changed while loading).
  int _request = 0;

  List<LoginHelpPerson> get visible {
    final needle = search.value.trim().toLowerCase();
    return people
        .where(
          (p) =>
              (filter.value == LoginHelpFilter.all ||
                  p.isMessaged == (filter.value == LoginHelpFilter.messaged)) &&
              (needle.isEmpty || p.matches(needle)),
        )
        .toList();
  }

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(() => search.value = searchController.text);
    unawaited(load()); // the count on the tab
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  String? get _token {
    final token = _authService.currentUser.value.token;
    return token == null || token.isEmpty ? null : token;
  }

  void openTab(bool loginHelp) {
    if (isOpen.value == loginHelp) return;
    isOpen.value = loginHelp;
    if (loginHelp) unawaited(load());
  }

  void setDays(int value) {
    if (days.value == value) return;
    days.value = value;
    unawaited(load());
  }

  Future<void> load() async {
    final token = _token;
    if (token == null) {
      errorMessage.value = 'Your login session is missing an access token.';
      return;
    }
    final request = ++_request;
    isLoading.value = true;
    try {
      final response = await _repository.getWaiting(days.value, token);
      if (request != _request) return;
      final data = response['data'];
      if (response['status'] != 'success' || data is! Map) {
        errorMessage.value =
            response['message']?.toString() ?? 'Could not load the list.';
        return;
      }
      people.assignAll(
        (data['people'] as List? ?? const []).whereType<Map>().map(
          (e) => LoginHelpPerson.fromJson(Map<String, dynamic>.from(e)),
        ),
      );
      total.value = int.tryParse('${data['total']}') ?? people.length;
      notMessaged.value = int.tryParse('${data['not_messaged']}') ?? 0;
      errorMessage.value = null;
    } catch (error) {
      if (request == _request) {
        errorMessage.value = error is TimeoutException
            ? 'The server took too long to answer.'
            : error.toString();
      }
    } finally {
      if (request == _request) isLoading.value = false;
    }
  }

  /// Returns null on success, otherwise the message to show.
  Future<String?> resetPassword(
    LoginHelpPerson person, {
    required String password,
    required String confirmation,
    required String note,
  }) async {
    final token = _token;
    if (token == null) return 'Your login session is missing an access token.';
    try {
      final response = await _repository.resetPassword(
        person.userId,
        password: password,
        confirmation: confirmation,
        note: note.trim(),
        token: token,
      );
      if (response['status'] == 'success') {
        unawaited(load());
        return null;
      }
      final errors = response['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        return first is List && first.isNotEmpty ? '${first.first}' : '$first';
      }
      return response['message']?.toString() ?? 'পাসওয়ার্ড রিসেট করা যায়নি';
    } catch (error) {
      // The request may have reached the server before it broke.
      return error is TimeoutException
          ? 'সার্ভার উত্তর দেয়নি। তালিকা রিফ্রেশ করে দেখুন পাসওয়ার্ড বদলেছে কিনা।'
          : error.toString();
    }
  }
}
