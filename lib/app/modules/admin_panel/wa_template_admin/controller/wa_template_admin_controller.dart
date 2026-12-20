import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../api_providers/custom_exceptions.dart';
import '../../../../services/auth_service.dart';
import '../model/wa_template_model.dart';
import '../repository/wa_template_repository.dart';

String _apiError(Map<String, dynamic> response, [String? fallback]) {
  final errors = response['errors'];
  if (errors is Map) {
    for (final value in errors.values) {
      if (value is List && value.isNotEmpty) return value.first.toString();
      if (value is String && value.isNotEmpty) return value;
    }
  }
  return response['message']?.toString() ?? fallback ?? 'Request failed.';
}

String _errorText(Object error) =>
    error is CustomException ? error.toString() : 'Something went wrong. Try again.';

/// WhatsApp Templates screen — mirrors the web `/admin-panel/whatsapp/templates`.
class WaTemplateAdminController extends GetxController {
  WaTemplateAdminController({
    required WaTemplateRepository repository,
    required AuthService authService,
  }) : _repository = repository,
       _authService = authService;

  factory WaTemplateAdminController.create() => WaTemplateAdminController(
    repository: WaTemplateRepository(),
    authService: Get.find<AuthService>(),
  );

  final WaTemplateRepository _repository;
  final AuthService _authService;

  final templates = <WaTemplateModel>[].obs;
  final variables = const WaTemplateVariables().obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();
  final busyId = RxnInt();

  // Filters
  final audienceFilter = ''.obs;
  final showInactive = true.obs;
  final searchController = TextEditingController();
  final search = ''.obs;

  // Editor (new / edit)
  final editing = Rxn<WaTemplateModel>();
  final formNameController = TextEditingController();
  final formBodyController = TextEditingController();
  final formAudience = 'lead'.obs;
  final formLanguage = 'bn'.obs;
  final formActive = true.obs;
  final formPreview = ''.obs;
  final formMissing = <String>[].obs;
  final isSaving = false.obs;
  Timer? _previewTimer;

  String? get _token {
    final token = _authService.currentUser.value.token;
    return token == null || token.isEmpty ? null : token;
  }

  List<WaTemplateModel> get visibleTemplates {
    final q = search.value.trim().toLowerCase();
    return templates.where((t) {
      if (!showInactive.value && !t.isActive) return false;
      if (q.isEmpty) return true;
      return '${t.name} ${t.body}'.toLowerCase().contains(q);
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(() => search.value = searchController.text);
    formBodyController.addListener(_schedulePreview);
    unawaited(refreshAll());
  }

  @override
  void onClose() {
    _previewTimer?.cancel();
    searchController.dispose();
    formNameController.dispose();
    formBodyController.dispose();
    super.onClose();
  }

  Future<void> refreshAll() async {
    await Future.wait([loadTemplates(), loadVariables()]);
  }

  Future<void> loadTemplates() async {
    final token = _token;
    if (token == null) {
      errorMessage.value = 'Your login session is missing an access token.';
      return;
    }
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final response = await _repository.getTemplates({
        if (audienceFilter.value.isNotEmpty) 'audience': audienceFilter.value,
      }, token);
      if (response['status'] != 'success') {
        errorMessage.value = _apiError(response, 'Could not load templates');
        return;
      }
      templates.assignAll(
        (response['data'] as List? ?? const [])
            .whereType<Map>()
            .map((e) => WaTemplateModel.fromJson(Map<String, dynamic>.from(e))),
      );
    } catch (error) {
      errorMessage.value = _errorText(error);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadVariables() async {
    final token = _token;
    if (token == null) return;
    try {
      final response = await _repository.getVariables(token);
      final data = response['data'];
      if (response['status'] == 'success' && data is Map) {
        variables.value = WaTemplateVariables.fromJson(
          Map<String, dynamic>.from(data),
        );
      }
    } catch (_) {
      // The editor still works without the placeholder list.
    }
  }

  void setAudienceFilter(String value) {
    audienceFilter.value = value;
    unawaited(loadTemplates());
  }

  // ---- Editor ------------------------------------------------------------

  void startEdit(WaTemplateModel? template) {
    editing.value = template;
    formNameController.text = template?.name ?? '';
    formBodyController.text = template?.body ?? '';
    formAudience.value = template?.audience ?? 'lead';
    formLanguage.value = template?.language ?? 'bn';
    formActive.value = template?.isActive ?? true;
    formPreview.value = '';
    formMissing.clear();
    _schedulePreview();
  }

  /// Puts `{key}` at the cursor of the body field.
  void insertVariable(String key) {
    final c = formBodyController;
    final text = c.text;
    final sel = c.selection;
    final start = sel.isValid ? sel.start : text.length;
    final end = sel.isValid ? sel.end : text.length;
    final token = '{$key}';
    c.value = TextEditingValue(
      text: text.replaceRange(start, end, token),
      selection: TextSelection.collapsed(offset: start + token.length),
    );
  }

  void _schedulePreview() {
    _previewTimer?.cancel();
    _previewTimer = Timer(const Duration(milliseconds: 450), _loadPreview);
  }

  /// The body filled in with example values (the server fills placeholders).
  Future<void> _loadPreview() async {
    final token = _token;
    final body = formBodyController.text;
    if (token == null || body.trim().isEmpty) {
      formPreview.value = '';
      return;
    }
    try {
      final response = await _repository.render({
        'body': body,
        'target_type': 'phone',
        'sample': true,
      }, token);
      final data = response['data'];
      if (response['status'] == 'success' && data is Map) {
        final result = WaRenderResult.fromJson(Map<String, dynamic>.from(data));
        formPreview.value = result.text;
      }
    } catch (_) {
      // Preview is a nice-to-have.
    }
  }

  /// Null on success, otherwise the message to show.
  Future<String?> save() async {
    final token = _token;
    if (token == null) return 'Your login session is missing an access token.';
    final name = formNameController.text.trim();
    final body = formBodyController.text.trim();
    if (name.isEmpty) return 'টেমপ্লেটের নাম দিন।';
    if (body.isEmpty) return 'মেসেজ লিখুন।';

    final payload = {
      'name': name,
      'audience': formAudience.value,
      'language': formLanguage.value,
      'body': body,
      'is_active': formActive.value,
    };
    isSaving.value = true;
    try {
      final current = editing.value;
      final response = current == null
          ? await _repository.createTemplate(payload, token)
          : await _repository.updateTemplate(current.id, payload, token);
      if (response['status'] != 'success') {
        return _apiError(response, 'Could not save the template');
      }
      await loadTemplates();
      return null;
    } catch (error) {
      return _errorText(error);
    } finally {
      isSaving.value = false;
    }
  }

  Future<String?> toggleActive(WaTemplateModel template) async {
    final token = _token;
    if (token == null) return 'Your login session is missing an access token.';
    busyId.value = template.id;
    try {
      final response = await _repository.updateTemplate(template.id, {
        'is_active': !template.isActive,
      }, token);
      if (response['status'] != 'success') {
        return _apiError(response, 'Could not update the template');
      }
      await loadTemplates();
      return null;
    } catch (error) {
      return _errorText(error);
    } finally {
      busyId.value = null;
    }
  }

  Future<String?> delete(WaTemplateModel template) async {
    final token = _token;
    if (token == null) return 'Your login session is missing an access token.';
    busyId.value = template.id;
    try {
      final response = await _repository.deleteTemplate(template.id, token);
      if (response['status'] != 'success') {
        return _apiError(response, 'Could not delete the template');
      }
      templates.removeWhere((t) => t.id == template.id);
      return null;
    } catch (error) {
      return _errorText(error);
    } finally {
      busyId.value = null;
    }
  }
}
