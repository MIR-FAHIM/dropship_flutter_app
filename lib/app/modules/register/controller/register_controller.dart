import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../api_providers/json_api.dart';
import '../../../common/site_links.dart';
import '../../login/controller/login_controller.dart';
import '../../login/models/login_identifier.dart';
import '../repository/register_repository.dart';
import '../view/register_success_dialog.dart';

/// A division, district or upazila.
class Place {
  Place.fromJson(Map<String, dynamic> json)
    : id = int.tryParse('${json['id']}') ?? 0,
      label = switch ('${json['bn_name'] ?? ''}') {
        '' => '${json['name'] ?? ''}',
        final String bangla => '${json['name'] ?? ''} ($bangla)',
      };

  final int id;
  final String label;
}

enum CodeState { none, checking, valid, invalid }

/// Dropshipper sign-up, same fields and rules as the website.
class RegisterController extends GetxController {
  RegisterController(this._repository);

  final RegisterRepository _repository;

  final name = TextEditingController();
  final businessName = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final sellerCode = TextEditingController();
  final password = TextEditingController();
  final confirmPassword = TextEditingController();
  final address = TextEditingController();

  final hidePassword = true.obs;
  final hideConfirm = true.obs;
  final hasPassword = false.obs;
  final addressLength = 0.obs;

  /// Field name (as in the API) → message.
  final errors = <String, String>{}.obs;
  final generalError = ''.obs;

  /// Set when this email already has an account.
  final duplicateMessage = ''.obs;
  final submitting = false.obs;

  final codeState = CodeState.none.obs;
  final codeOwner = ''.obs;
  Timer? _codeTimer;

  final divisions = <Place>[].obs;
  final districts = <Place>[].obs;
  final upazilas = <Place>[].obs;
  final divisionId = RxnInt();
  final districtId = RxnInt();
  final upazilaId = RxnInt();

  /// Which list is loading: division, district or upazila.
  final loadingPlaces = ''.obs;

  static final _codePattern = RegExp(r'^RS-[A-Z0-9]{6}$');
  static final _phonePattern = RegExp(r'^(?:\+?8801|01)[3-9]\d{8}$');

  @override
  void onInit() {
    super.onInit();
    unawaited(loadDivisions());
  }

  @override
  void onClose() {
    _codeTimer?.cancel();
    for (final field in [
      name,
      businessName,
      email,
      phone,
      sellerCode,
      password,
      confirmPassword,
      address,
    ]) {
      field.dispose();
    }
    super.onClose();
  }

  /// The user is editing [field], so its old message goes away.
  void edited(String field) {
    errors.remove(field);
    generalError.value = '';
    if (field == 'email' || field == 'phone') duplicateMessage.value = '';
    if (field == 'password') {
      hasPassword.value = password.text.isNotEmpty;
      if (password.text.isEmpty) confirmPassword.clear();
    }
    if (field == 'address') addressLength.value = address.text.length;
    if (field == 'seller_code') _checkCode();
  }

  String get _code => sellerCode.text.trim().toUpperCase();

  void _checkCode() {
    _codeTimer?.cancel();
    codeState.value = CodeState.none;
    final code = _code;
    if (!_codePattern.hasMatch(code)) return;
    _codeTimer = Timer(const Duration(milliseconds: 300), () async {
      codeState.value = CodeState.checking;
      final reply = await _repository.checkSellerCode(code);
      if (isClosed || code != _code) return;
      if (!reply.ok) {
        codeState.value = CodeState.none; // The API checks it again on submit.
      } else if (reply.dataMap['valid'] == true) {
        codeOwner.value = '${reply.dataMap['seller_name'] ?? ''}';
        codeState.value = CodeState.valid;
      } else {
        codeState.value = CodeState.invalid;
      }
    });
  }

  Future<void> loadDivisions() async {
    divisions.value = await _places('division', _repository.divisions);
  }

  Future<void> chooseDivision(int? id) async {
    if (id == divisionId.value) return;
    divisionId.value = id;
    districtId.value = null;
    upazilaId.value = null;
    districts.clear();
    upazilas.clear();
    if (id == null) return;
    final rows = await _places('district', () => _repository.districts(id));
    if (divisionId.value == id) districts.value = rows;
  }

  Future<void> chooseDistrict(int? id) async {
    if (id == districtId.value) return;
    districtId.value = id;
    upazilaId.value = null;
    upazilas.clear();
    if (id == null) return;
    final rows = await _places('upazila', () => _repository.upazilas(id));
    if (districtId.value == id) upazilas.value = rows;
  }

  Future<List<Place>> _places(
    String kind,
    Future<ApiReply> Function() load,
  ) async {
    loadingPlaces.value = kind;
    final reply = await load();
    if (loadingPlaces.value == kind) loadingPlaces.value = '';
    return [for (final row in asRows(reply.data)) Place.fromJson(row)];
  }

  Map<String, String> validate() {
    final result = <String, String>{};
    final fullName = name.text.trim();
    if (fullName.isEmpty) {
      result['name'] = 'আপনার পুরো নাম আবশ্যক (Full Name is required)';
    } else if (fullName.length < 2) {
      result['name'] = 'নাম কমপক্ষে ২ অক্ষরের হতে হবে (Min 2 characters)';
    } else if (fullName.length > 191) {
      result['name'] = 'নাম ১৯১ অক্ষরের মধ্যে হতে হবে (Max 191 characters)';
    }
    if (businessName.text.trim().length > 255) {
      result['business_name'] =
          'ব্যবসার নাম ২৫৫ অক্ষরের মধ্যে হতে হবে (Max 255 characters)';
    }
    final mail = email.text.trim();
    if (mail.isEmpty) {
      result['email'] = 'ইমেইল ঠিকানা আবশ্যক (Email address is required)';
    } else if (!LoginIdentifier.isEmail(mail)) {
      result['email'] =
          'সঠিক ইমেইল ঠিকানা প্রদান করুন (Enter a valid email address)';
    }
    if (phone.text.trim().isEmpty) {
      result['phone'] = 'ফোন নম্বর আবশ্যক (Phone number is required)';
    } else if (!_phonePattern.hasMatch(_cleanPhone)) {
      result['phone'] = 'সঠিক বাংলাদেশী মোবাইল নম্বর দিন (যেমন: 017XXXXXXXX)';
    }
    if (password.text.isNotEmpty) {
      if (password.text.length < 4) {
        result['password'] =
            'পাসওয়ার্ড কমপক্ষে ৪ অক্ষরের হতে হবে (Min 4 characters)';
      }
      if (confirmPassword.text != password.text) {
        result['password_confirmation'] =
            'পাসওয়ার্ড দুটি মেলেনি (Passwords do not match)';
      }
    }
    if (address.text.trim().length > 300) {
      result['address'] =
          'ঠিকানা ৩০০ অক্ষরের মধ্যে হতে হবে (Max 300 characters)';
    }
    return result;
  }

  String get _cleanPhone => phone.text.trim().replaceAll(RegExp(r'[\s-]'), '');

  Map<String, dynamic> get _form => {
    'name': name.text.trim(),
    'email': email.text.trim(),
    'phone': _cleanPhone,
    if (businessName.text.trim().isNotEmpty)
      'business_name': businessName.text.trim(),
    // Left out when empty: the API then makes one from the phone number.
    if (password.text.isNotEmpty) 'password': password.text,
    if (address.text.trim().isNotEmpty) 'address': address.text.trim(),
    'division_id': ?divisionId.value,
    'district_id': ?districtId.value,
    'upazila_id': ?upazilaId.value,
    if (_code.isNotEmpty) 'seller_code': _code,
  };

  /// True when the account was made. False leaves the reason on the form.
  Future<bool> submit() async {
    if (submitting.value) return false;
    generalError.value = '';
    duplicateMessage.value = '';
    errors.value = validate();
    if (errors.isNotEmpty) {
      generalError.value = errors.values.first;
      return false;
    }

    submitting.value = true;
    final form = _form;
    final reply = await _repository.register(form);
    if (isClosed) return false;
    submitting.value = false;

    if (reply.ok) {
      final user = asMap(reply.dataMap['user']);
      Get.dialog(
        RegisterSuccessDialog(
          name: '${user['name'] ?? form['name']}',
          email: '${user['email'] ?? form['email']}',
          phone: '${user['phone'] ?? form['phone']}',
          approved: reply.dataMap['approved'] == true,
          onLogin: goToLogin,
        ),
        barrierDismissible: false,
      );
      return true;
    }
    _showProblem(reply);
    return false;
  }

  void _showProblem(ApiReply reply) {
    final text = reply.message.toLowerCase();
    if (reply.status == 409 ||
        text.contains('already registered') ||
        text.contains('awaiting admin activation') ||
        text.contains('pending activation')) {
      duplicateMessage.value = reply.message;
      errors.addAll(reply.fieldErrors);
    } else if (reply.status == 422 && reply.fieldErrors.isNotEmpty) {
      errors.value = reply.fieldErrors;
      generalError.value = reply.fieldErrors.values.first;
    } else if (reply.status >= 500) {
      generalError.value =
          'সার্ভারে সমস্যা হয়েছে। অনুগ্রহ করে কিছুক্ষণ পর পুনরায় চেষ্টা করুন '
          'অথবা সাপোর্টে যোগাযোগ করুন।';
    } else {
      generalError.value = reply.problem(
        'রেজিস্ট্রেশন সম্পন্ন করা যায়নি। অনুগ্রহ করে পুনরায় চেষ্টা করুন।',
      );
    }
  }

  /// The email has an account that an admin has not activated yet.
  bool get awaitingActivation =>
      duplicateMessage.value.toLowerCase().contains('awaiting');

  void goToLogin() => LoginController.reopen(email: email.text.trim());

  void askForActivation() => SiteLinks.openWhatsApp(
    'Hello ResellerBrain Support,\nMy dropshipper account '
    '(${email.text.trim()}) is awaiting activation. '
    'Could you please review and activate it?',
  );
}
