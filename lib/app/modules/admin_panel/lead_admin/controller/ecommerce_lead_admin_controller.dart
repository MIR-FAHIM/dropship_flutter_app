import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../services/auth_service.dart';
import '../model/ecommerce_lead_admin_model.dart';
import '../repository/lead_admin_repository.dart';

/// Ecommerce website leads — mirrors `/admin-panel/leads/ecommerce`.
class EcommerceLeadAdminController extends GetxController {
  EcommerceLeadAdminController({
    required LeadAdminRepository repository,
    required AuthService authService,
  }) : _repository = repository,
       _authService = authService;

  factory EcommerceLeadAdminController.create() => EcommerceLeadAdminController(
    repository: LeadAdminRepository(),
    authService: Get.find<AuthService>(),
  );

  final LeadAdminRepository _repository;
  final AuthService _authService;

  final leads = <EcommerceLeadAdminModel>[].obs;
  final status = ''.obs;
  final currentPage = 1.obs;
  final lastPage = 1.obs;
  final total = 0.obs;
  final isLoading = false.obs;
  final isSaving = false.obs;
  final errorMessage = RxnString();

  final updatingStatus = ''.obs;
  final noteController = TextEditingController();

  int _generation = 0;
  bool _loaded = false;

  void ensureLoaded() {
    if (_loaded) return;
    _loaded = true;
    load();
  }

  void prepareStatusUpdate(EcommerceLeadAdminModel lead) {
    updatingStatus.value = lead.status == 'new' ? 'contacted' : lead.status;
    noteController.text = lead.adminNote;
  }

  @override
  void onClose() {
    noteController.dispose();
    super.onClose();
  }

  Future<void> load() async {
    final generation = ++_generation;
    final token = _authService.currentUser.value.token;
    if (token == null || token.isEmpty) {
      errorMessage.value = 'Your login session is missing an access token.';
      return;
    }
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final response = await _repository.getEcommerceLeads({
        'page': '${currentPage.value}',
        if (status.value.isNotEmpty) 'status': status.value,
      }, token);
      if (generation != _generation) return;
      if (response['status'] != 'success') {
        throw FormatException(
          apiErrorMessage(response, 'ডেটা লোড করতে সমস্যা হয়েছে।'),
        );
      }
      final page = response['data'] is Map
          ? Map<String, dynamic>.from(response['data'] as Map)
          : const <String, dynamic>{};
      final list = page['data'];
      leads.assignAll(
        (list is List ? list : const []).whereType<Map>().map(
          (e) => EcommerceLeadAdminModel.fromJson(Map<String, dynamic>.from(e)),
        ),
      );
      currentPage.value = _int(page['current_page'], 1);
      lastPage.value = _int(page['last_page'], 1);
      total.value = _int(page['total'], 0);
    } catch (error) {
      if (generation == _generation) {
        errorMessage.value = error.toString().replaceFirst(
          'FormatException: ',
          '',
        );
      }
    } finally {
      if (generation == _generation) isLoading.value = false;
    }
  }

  void setStatus(String value) {
    status.value = value;
    currentPage.value = 1;
    load();
  }

  void changePage(int page) {
    if (page < 1 || page > lastPage.value || page == currentPage.value) return;
    currentPage.value = page;
    load();
  }

  /// Returns null on success, otherwise the message to show.
  Future<String?> updateStatus(
    EcommerceLeadAdminModel lead,
    String newStatus,
    String note,
  ) async {
    final token = _authService.currentUser.value.token;
    if (token == null || token.isEmpty) {
      return 'Your login session is missing an access token.';
    }
    isSaving.value = true;
    try {
      final response = await _repository.updateEcommerceLeadStatus(lead.id, {
        'status': newStatus,
        'admin_note': note,
      }, token);
      if (response['status'] != 'success') {
        return apiErrorMessage(response, 'আপডেট করতে সমস্যা হয়েছে');
      }
      await load();
      return null;
    } catch (error) {
      return error.toString();
    } finally {
      isSaving.value = false;
    }
  }
}

int _int(dynamic value, int fallback) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? fallback;
