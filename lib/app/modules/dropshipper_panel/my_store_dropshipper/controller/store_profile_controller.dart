import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../../services/auth_service.dart';
import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../common/bangla.dart';
import '../../common/photo_picker.dart';
import '../repository/my_store_repository.dart';
import 'my_store_controller.dart';

/// The shop's own information, and its Facebook Pixel.
class StoreProfileController extends GetxController {
  StoreProfileController(this._repository, this.root, this._picker);

  final MyStoreRepository _repository;
  final RootDropshipperController root;
  final PhotoPicker _picker;

  static const _maxLogo = 5 * 1024 * 1024;
  static const themes = {
    'default': 'default',
    'modern': 'modern',
    'classic': 'classic',
  };
  static const statuses = {'active': 'active', 'inactive': 'inactive'};

  final loading = true.obs;
  final problem = ''.obs;

  /// As the server has it; empty when there is no shop yet.
  final profile = <String, dynamic>{}.obs;

  /// Name for the server → its text box.
  final fields = {
    for (final name in const [
      'shop_name',
      'phone',
      'whatsapp',
      'facebook_url',
      'website',
      'address',
      'details',
      'facebook_pixel_id',
    ])
      name: TextEditingController(),
  };
  final theme = 'default'.obs;
  final status = 'active'.obs;
  final logo = Rxn<UploadPicture>();
  final logoError = ''.obs;

  /// Only for a new token: the saved one never comes back.
  final tokenField = TextEditingController();
  final clearToken = false.obs;

  /// The typed Pixel ID without spaces and dashes.
  final pixelId = ''.obs;

  final testField = TextEditingController();
  final testing = false.obs;

  final saving = false.obs;
  final errors = <String>[].obs;

  int? get _userId => Get.find<AuthService>().currentUser.value.id;

  int? get id {
    final value = asNumber(profile['id']).toInt();
    return value > 0 ? value : null;
  }

  static bool _isPixelId(String text) => RegExp(r'^\d{10,20}$').hasMatch(text);

  bool get pixelWrong => pixelId.isNotEmpty && !_isPixelId(pixelId.value);

  bool get pixelConnected =>
      _isPixelId(pixelId.value) &&
      '${profile['facebook_pixel_id'] ?? ''}' == pixelId.value;

  bool get tokenSaved =>
      profile['facebook_capi_connected'] == true ||
      profile['facebook_capi_connected'] == 1;

  /// Our server also tells Facebook about the orders.
  bool get serverOn => tokenSaved && !clearToken.value;

  bool _filled = false;

  @override
  void onInit() {
    super.onInit();
    ever(root.path, _opened);
    _opened(root.path.value);
  }

  @override
  void onClose() {
    for (final field in [...fields.values, tokenField, testField]) {
      field.dispose();
    }
    super.onClose();
  }

  void _opened(String path) {
    if (MyStoreController.owns(path) &&
        MyStoreController.tabIn(path) == StoreTab.information &&
        !_filled) {
      unawaited(load());
    }
  }

  Future<void> load() async {
    final userId = _userId;
    if (userId == null || saving.value) return;
    problem.value = '';
    if (!_filled) loading.value = true;
    final reply = await _repository.profile(userId);
    if (isClosed) return;
    loading.value = false;
    // 404: they have no shop yet, so the form is empty.
    if (!reply.ok && reply.status != 404) {
      final text = reply.problem('Failed to load store profile.');
      if (_filled) {
        showLeadSnack(text, error: true);
      } else {
        problem.value = text;
      }
      return;
    }
    _fill(reply.ok ? profileIn(reply.data) : const {});
  }

  /// One profile, or a list with it.
  static Map<String, dynamic> profileIn(dynamic data) {
    final rows = asRows(data);
    return rows.isNotEmpty ? rows.first : asMap(data is List ? null : data);
  }

  void _fill(Map<String, dynamic> saved) {
    _filled = true;
    profile.value = saved;
    for (final MapEntry(key: name, value: field) in fields.entries) {
      field.text = '${saved[name] ?? ''}';
    }
    pixelId.value = fields['facebook_pixel_id']!.text;
    theme.value = '${saved['theme'] ?? 'default'}';
    status.value = '${saved['status'] ?? 'active'}';
    logo.value = null;
    logoError.value = '';
    tokenField.clear();
    clearToken.value = false;
    errors.clear();
  }

  void pixelTyped(String text) =>
      pixelId.value = latinDigits(text).replaceAll(RegExp(r'[\s-]+'), '');

  Future<void> chooseLogo() async {
    final Uint8List? bytes;
    try {
      bytes = await _picker.pick();
    } catch (_) {
      logoError.value = 'Could not open the photo.';
      return;
    }
    if (isClosed || bytes == null) return;
    final picture = UploadPicture.of(bytes);
    logoError.value = picture == null
        ? 'Please select a JPG, PNG, or WebP image'
        : bytes.length > _maxLogo
        ? 'The logo must be 5 MB or smaller.'
        : '';
    if (logoError.isEmpty) logo.value = picture;
  }

  Future<void> save() async {
    final userId = _userId;
    if (saving.value || userId == null) return;
    if (pixelWrong) {
      showLeadSnack('Pixel ID ঠিক নেই। আবার দেখুন।', error: true);
      return;
    }
    saving.value = true;
    errors.clear();
    final token = tokenField.text.trim();
    final before = id;
    final reply = await _repository.saveProfile(before, {
      'reseller_id': '$userId',
      for (final MapEntry(:key, :value) in fields.entries)
        key: value.text.trim(),
      'facebook_pixel_id': pixelId.value,
      if (clearToken.value)
        'clear_facebook_capi_token': '1'
      else if (token.isNotEmpty)
        'facebook_capi_token': token,
      'theme': theme.value,
      'status': status.value,
    }, logo.value);
    if (isClosed) return;
    saving.value = false;
    if (!reply.ok) {
      errors.value = reply.fieldErrors.values.toList();
      showLeadSnack(reply.problem('Store profile save failed'), error: true);
      return;
    }
    root.tracker.track(
      'store.profile_save',
      value: before == null ? 'create' : 'update',
    );
    showLeadSnack('Store profile saved successfully');
    final saved = profileIn(reply.data);
    if (saved['id'] == null) {
      await load();
    } else {
      _fill(saved);
    }
  }

  Future<void> sendTest() async {
    final code = testField.text.trim();
    if (testing.value || id == null) return;
    if (code.isEmpty) {
      showLeadSnack(
        'Events Manager → Test events থেকে টেস্ট কোডটি দিন',
        error: true,
      );
      return;
    }
    testing.value = true;
    final reply = await _repository.testPixel(id!, code);
    if (isClosed) return;
    testing.value = false;
    if (reply.ok) {
      showLeadSnack(
        'টেস্ট ইভেন্ট পাঠানো হয়েছে — Events Manager → Test events এ দেখুন।',
      );
    } else {
      showLeadSnack(reply.problem('টেস্ট ইভেন্ট পাঠানো যায়নি।'), error: true);
    }
  }
}
