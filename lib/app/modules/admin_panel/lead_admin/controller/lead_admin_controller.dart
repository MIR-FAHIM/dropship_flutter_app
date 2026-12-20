import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../../services/auth_service.dart';
import '../model/lead_admin_model.dart';
import '../repository/lead_admin_repository.dart';
import '../view/lead_admin_helpers.dart';

/// Result of a write call: null on success, otherwise the message to show.
typedef LeadActionError = String?;

/// Lead Manager — mirrors `/admin-panel/leads/manage` on the web.
class LeadAdminController extends GetxController {
  LeadAdminController({
    required LeadAdminRepository repository,
    required AuthService authService,
  }) : _repository = repository,
       _authService = authService;

  factory LeadAdminController.create() => LeadAdminController(
    repository: LeadAdminRepository(),
    authService: Get.find<AuthService>(),
  );

  static const perPageOptions = [10, 20, 50, 100];

  final LeadAdminRepository _repository;
  final AuthService _authService;

  // List + pagination
  final leads = <LeadAdminModel>[].obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();
  final currentPage = 1.obs;
  final lastPage = 1.obs;
  final perPage = 20.obs;
  final total = 0.obs;
  final from = 0.obs;
  final to = 0.obs;

  // Stats + tags
  final stats = const LeadStatsModel().obs;
  final tags = <LeadTagModel>[].obs;

  // Filters (same keys as the web URL params)
  final status = ''.obs;
  final role = ''.obs;
  final followup = ''.obs; // a follow-up tag, or 'scheduled' / 'today'
  final productTagId = ''.obs;
  final source = ''.obs;
  final dateFrom = ''.obs;
  final dateTo = ''.obs;
  final dateLabel = ''.obs;
  final searchController = TextEditingController();
  final searchQuery = ''.obs;
  final scrollController = ScrollController();

  // Busy flags
  final isSaving = false.obs;
  final busyLeadId = RxnInt();

  // ---- Form State (owned by controller to uphold strict GetX rules) ----
  final formNameController = TextEditingController();
  final formPhoneController = TextEditingController();
  final formPageLinkController = TextEditingController();
  final formNoteController = TextEditingController();
  final newTagController = TextEditingController();
  final followupNoteController = TextEditingController();

  final editingLead = Rxn<LeadAdminModel>();
  final formRole = 'dropshipper'.obs;
  final formStatus = 'new'.obs;
  final formFollowup = ''.obs;
  final formTagId = RxnString();
  final formNextCall = Rxn<DateTime>();
  final formAddingTag = false.obs;
  final formSavingTag = false.obs;
  final formError = RxnString();

  // Follow-up & Activity Sheet State
  final noteLead = Rxn<LeadAdminModel>();
  final noteFollowupTag = ''.obs;
  final noteNextCall = Rxn<DateTime>();
  final noteActivities = <LeadActivityModel>[].obs;
  final isLoadingActivities = false.obs;

  Timer? _searchDebounce;
  int _generation = 0;
  bool _loaded = false;
  String _appliedSearch = '';

  bool get hasFilters =>
      status.value.isNotEmpty ||
      role.value.isNotEmpty ||
      followup.value.isNotEmpty ||
      productTagId.value.isNotEmpty ||
      source.value.isNotEmpty ||
      dateFrom.value.isNotEmpty ||
      dateTo.value.isNotEmpty ||
      searchQuery.value.trim().isNotEmpty;

  String? tagName(int? id) =>
      id == null ? null : tags.firstWhereOrNull((t) => t.id == id)?.name;

  String? get _token {
    final token = _authService.currentUser.value.token;
    return token == null || token.isEmpty ? null : token;
  }

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(() {
      searchQuery.value = searchController.text;
      if (searchController.text.trim() == _appliedSearch) return;
      _searchDebounce?.cancel();
      _searchDebounce = Timer(const Duration(milliseconds: 400), _reset);
    });
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    searchController.dispose();
    scrollController.dispose();
    formNameController.dispose();
    formPhoneController.dispose();
    formPageLinkController.dispose();
    formNoteController.dispose();
    newTagController.dispose();
    followupNoteController.dispose();
    super.onClose();
  }

  /// The view is built when its drawer page opens; load once, keep state.
  void ensureLoaded() {
    if (_loaded) return;
    _loaded = true;
    refreshAll();
  }

  Future<void> refreshAll() async {
    await Future.wait([loadLeads(), loadStats(), loadTags()]);
  }

  Future<void> loadLeads() async {
    final generation = ++_generation;
    final token = _token;
    if (token == null) {
      errorMessage.value = 'Your login session is missing an access token.';
      return;
    }
    _searchDebounce?.cancel();
    _appliedSearch = searchController.text.trim();
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final response = await _repository.getLeads(_params(), token);
      if (generation != _generation) return;
      if (response['status'] != 'success') {
        throw FormatException(
          apiErrorMessage(response, 'Could not load leads.'),
        );
      }
      final page = response['data'] is Map
          ? Map<String, dynamic>.from(response['data'] as Map)
          : const <String, dynamic>{};
      final list = page['data'];
      leads.assignAll(
        (list is List ? list : const []).whereType<Map>().map(
          (e) => LeadAdminModel.fromJson(Map<String, dynamic>.from(e)),
        ),
      );
      currentPage.value = _int(page['current_page'], 1);
      lastPage.value = _int(page['last_page'], 1);
      total.value = _int(page['total'], 0);
      from.value = _int(page['from'], 0);
      to.value = _int(page['to'], 0);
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

  Future<void> loadStats() async {
    final token = _token;
    if (token == null) return;
    try {
      final response = await _repository.getStats(token);
      final data = response['data'];
      if (response['status'] == 'success' && data is Map) {
        stats.value = LeadStatsModel.fromJson(Map<String, dynamic>.from(data));
      }
    } catch (_) {
      // Stats are secondary; the list shows its own error.
    }
  }

  Future<void> loadTags() async {
    final token = _token;
    if (token == null) return;
    try {
      final response = await _repository.getTags(token);
      final data = response['data'];
      if (response['status'] == 'success' && data is List) {
        tags.assignAll(
          data.whereType<Map>().map(
            (e) => LeadTagModel.fromJson(Map<String, dynamic>.from(e)),
          ),
        );
      }
    } catch (_) {
      // Tag pickers fall back to "No tag".
    }
  }

  Map<String, String> _params() {
    final schedule = followup.value == 'scheduled' || followup.value == 'today';
    final params = <String, String>{
      'page': '${currentPage.value}',
      'per_page': '${perPage.value}',
      if (status.value.isNotEmpty) 'status': status.value,
      if (role.value.isNotEmpty) 'role': role.value,
      if (followup.value.isNotEmpty && !schedule)
        'followup_tag': followup.value,
      if (schedule) 'schedule': followup.value,
      if (productTagId.value.isNotEmpty) 'product_tag_id': productTagId.value,
      if (source.value.isNotEmpty) 'source': source.value,
      if (dateFrom.value.isNotEmpty) 'date_from': dateFrom.value,
      if (dateTo.value.isNotEmpty) 'date_to': dateTo.value,
      if (_appliedSearch.isNotEmpty) 'search': _appliedSearch,
    };
    return params;
  }

  void _reset() {
    currentPage.value = 1;
    if (scrollController.hasClients) scrollController.jumpTo(0);
    loadLeads();
  }

  // ---- Filters -----------------------------------------------------------

  void setStatus(String value) {
    status.value = value;
    _reset();
  }

  void setRole(String value) {
    role.value = value;
    _reset();
  }

  void setFollowup(String value) {
    followup.value = value;
    _reset();
  }

  void setProductTag(String value) {
    productTagId.value = value;
    _reset();
  }

  void setSource(String value) {
    source.value = value;
    _reset();
  }

  void setDateRange(String fromDate, String toDate, {String label = ''}) {
    dateFrom.value = fromDate;
    dateTo.value = toDate;
    dateLabel.value = label;
    _reset();
  }

  void clearSearch() {
    _searchDebounce?.cancel();
    searchController.clear();
    searchQuery.value = '';
    _reset();
  }

  void resetFilters() {
    status.value = '';
    role.value = '';
    followup.value = '';
    productTagId.value = '';
    source.value = '';
    dateFrom.value = '';
    dateTo.value = '';
    dateLabel.value = '';
    _searchDebounce?.cancel();
    searchController.clear();
    searchQuery.value = '';
    _reset();
  }

  void changePage(int page) {
    if (page < 1 || page > lastPage.value || page == currentPage.value) return;
    currentPage.value = page;
    if (scrollController.hasClients) scrollController.jumpTo(0);
    loadLeads();
  }

  void changePerPage(int value) {
    if (value == perPage.value) return;
    perPage.value = value;
    _reset();
  }

  // ---- Form Lifecycle & Actions (Stateless Form support) -----------------

  void prepareCreateLead() {
    editingLead.value = null;
    formNameController.clear();
    formPhoneController.clear();
    formPageLinkController.clear();
    formNoteController.clear();
    newTagController.clear();
    formRole.value = 'dropshipper';
    formStatus.value = 'new';
    formFollowup.value = '';
    formTagId.value = null;
    formNextCall.value = null;
    formAddingTag.value = false;
    formSavingTag.value = false;
    formError.value = null;
  }

  void prepareEditLead(LeadAdminModel lead) {
    editingLead.value = lead;
    formNameController.text = lead.name;
    formPhoneController.text = lead.phone;
    formPageLinkController.text = lead.pageLink;
    formNoteController.text = lead.note;
    newTagController.clear();
    formRole.value = lead.role.isEmpty ? 'dropshipper' : lead.role;
    formStatus.value = lead.status.isEmpty ? 'new' : lead.status;
    formFollowup.value = lead.followupTag;
    formTagId.value = lead.productTagId?.toString();
    formNextCall.value = lead.nextCallAt;
    formAddingTag.value = false;
    formSavingTag.value = false;
    formError.value = null;
  }

  void prepareNoteSheet(LeadAdminModel lead) {
    noteLead.value = lead;
    noteFollowupTag.value = lead.followupTag;
    noteNextCall.value = lead.nextCallAt;
    followupNoteController.text = lead.note;
    noteActivities.clear();
    isLoadingActivities.value = true;
    loadActivities(lead.id).then((items) {
      noteActivities.assignAll(items);
      isLoadingActivities.value = false;
    });
  }

  void addTimestampToNote() {
    final stamp = leadDateTime(DateTime.now().toUtc());
    final prev = followupNoteController.text.trimRight();
    followupNoteController.text = '${prev.isEmpty ? '' : '$prev\n'}[$stamp] ';
    followupNoteController.selection = TextSelection.collapsed(
      offset: followupNoteController.text.length,
    );
  }

  Future<bool> saveLeadForm() async {
    final phone = formPhoneController.text.trim();
    if (phone.isEmpty) {
      formError.value = 'Phone number is required.';
      return false;
    }
    formError.value = null;

    String? nullIfEmpty(String value) =>
        value.trim().isEmpty ? null : value.trim();

    final body = <String, dynamic>{
      'role': formRole.value,
      'name': nullIfEmpty(formNameController.text),
      'phone': phone,
      'page_link': nullIfEmpty(formPageLinkController.text),
      'product_tag_id': formTagId.value == null
          ? null
          : int.tryParse(formTagId.value!),
      'note': nullIfEmpty(formNoteController.text),
    };

    final isEdit = editingLead.value != null;
    if (isEdit) {
      body.addAll({
        'status': formStatus.value,
        'followup_tag': formFollowup.value.isEmpty ? null : formFollowup.value,
        'next_call_at': formNextCall.value?.toUtc().toIso8601String(),
      });
      final error = await updateLead(editingLead.value!.id, body);
      if (error != null) {
        formError.value = error;
        return false;
      }
      showLeadSnack('Lead updated successfully');
      return true;
    } else {
      final (error, warning) = await createLead(body);
      if (error != null) {
        formError.value = error;
        return false;
      }
      showLeadSnack(
        warning ?? 'Lead saved successfully',
        warning: warning != null,
      );
      return true;
    }
  }

  Future<bool> saveFollowupNote() async {
    final lead = noteLead.value;
    if (lead == null) return false;

    final error = await updateLead(lead.id, {
      'followup_tag': noteFollowupTag.value.isEmpty
          ? null
          : noteFollowupTag.value,
      'next_call_at': noteNextCall.value?.toUtc().toIso8601String(),
      'note': followupNoteController.text.trim().isEmpty
          ? null
          : followupNoteController.text,
    });

    if (error != null) {
      showLeadSnack(error, error: true);
      return false;
    }
    showLeadSnack('Follow-up updated successfully');
    return true;
  }

  Future<void> createProductTagFromForm() async {
    final name = newTagController.text.trim();
    if (name.isEmpty) return;
    formSavingTag.value = true;
    final (error, id) = await createTag(name);
    formSavingTag.value = false;
    if (error == null) {
      formTagId.value = id?.toString();
      formAddingTag.value = false;
      newTagController.clear();
      showLeadSnack('Product tag added');
    } else {
      showLeadSnack(error, error: true);
    }
  }

  void copyText(String text, String label) {
    if (text.isEmpty) return;
    Clipboard.setData(ClipboardData(text: text));
    Get.rawSnackbar(
      messageText: Row(
        children: [
          Icon(Icons.copy_rounded, color: AppColors.primaryColor, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$label copied to clipboard',
              style: TextStyle(
                color: AppColors.homeTextColor1,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
      backgroundColor: const Color(0xFF142030),
      borderRadius: 12,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 2),
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  Future<void> makePhoneCall(String phone, [LeadAdminModel? lead]) async {
    final uri = telUriFor(phone);
    await launchLeadUri(uri);
    if (lead != null) {
      unawaited(logContact(lead, 'call'));
    }
  }

  // ---- Writes ------------------------------------------------------------

  /// Returns (error, warning). Warning is set when the phone already belongs
  /// to a registered dropshipper (saved and linked).
  Future<(String?, String?)> createLead(Map<String, dynamic> body) async {
    final token = _token;
    if (token == null) {
      return ('Your login session is missing an access token.', null);
    }
    isSaving.value = true;
    try {
      final response = await _repository.createLead(body, token);
      if (response['status'] != 'success') {
        var message = apiErrorMessage(response, 'Could not save the lead');
        final errors = response['errors'];
        if (errors is Map && errors['existing_lead_id'] != null) {
          message = '$message (Lead #${errors['existing_lead_id']})';
        }
        return (message, null);
      }
      final data = response['data'];
      final matched = data is Map ? data['matched_dropshipper'] : null;
      String? warning;
      if (matched is Map) {
        final name = matched['name']?.toString() ?? '';
        warning =
            'Saved. ${name.isEmpty ? 'This number' : name} is already a registered dropshipper (linked).';
      }
      await _afterWrite();
      return (null, warning);
    } catch (error) {
      return (error.toString(), null);
    } finally {
      isSaving.value = false;
    }
  }

  Future<LeadActionError> updateLead(int id, Map<String, dynamic> body) async {
    final token = _token;
    if (token == null) return 'Your login session is missing an access token.';
    isSaving.value = true;
    busyLeadId.value = id;
    try {
      final response = await _repository.updateLead(id, body, token);
      if (response['status'] != 'success') {
        return apiErrorMessage(response, 'Could not update the lead');
      }
      final data = response['data'];
      if (data is Map) {
        final updated = LeadAdminModel.fromJson(
          Map<String, dynamic>.from(data),
        );
        final index = leads.indexWhere((l) => l.id == id);
        if (index != -1) leads[index] = updated;
      }
      unawaited(loadStats());
      return null;
    } catch (error) {
      return error.toString();
    } finally {
      isSaving.value = false;
      busyLeadId.value = null;
    }
  }

  Future<LeadActionError> deleteLead(LeadAdminModel lead) async {
    final token = _token;
    if (token == null) return 'Your login session is missing an access token.';
    busyLeadId.value = lead.id;
    try {
      final response = await _repository.deleteLead(lead.id, token);
      if (response['status'] != 'success') {
        return apiErrorMessage(response, 'Could not delete the lead');
      }
      await _afterWrite();
      return null;
    } catch (error) {
      return error.toString();
    } finally {
      busyLeadId.value = null;
    }
  }

  /// Fire-and-forget like the web: open the app, then log the contact.
  /// Reloads one lead (after a WhatsApp template was sent: the server already
  /// logged the contact, so the list and stats are refreshed from it).
  Future<void> refreshLead(int id) async {
    final token = _token;
    if (token == null) return;
    try {
      final response = await _repository.getLead(id, token);
      final data = response['data'];
      if (response['status'] == 'success' && data is Map) {
        final json = Map<String, dynamic>.from(data);
        final leadJson = json['lead'] is Map ? Map<String, dynamic>.from(json['lead'] as Map) : json;
        final updated = LeadAdminModel.fromJson(leadJson);
        final index = leads.indexWhere((l) => l.id == id);
        if (index != -1) leads[index] = updated;
      }
    } catch (_) {
      // The list refreshes on the next load anyway.
    }
    unawaited(loadStats());
  }

  Future<void> logContact(LeadAdminModel lead, String channel) async {
    final token = _token;
    if (token == null) return;
    try {
      final response = await _repository.logContact(lead.id, channel, token);
      final data = response['data'];
      if (response['status'] == 'success' && data is Map) {
        final updated = LeadAdminModel.fromJson(
          Map<String, dynamic>.from(data),
        );
        final index = leads.indexWhere((l) => l.id == lead.id);
        if (index != -1) leads[index] = updated;
        unawaited(loadStats());
      }
    } catch (_) {
      // Logging failure must not block contacting the lead.
    }
  }

  Future<LeadActionError> activateAccount(LeadAdminModel lead) async {
    final token = _token;
    final userId = lead.userId ?? lead.user?.id;
    if (token == null) return 'Your login session is missing an access token.';
    if (userId == null) return 'This lead has no linked account.';
    busyLeadId.value = lead.id;
    try {
      final response = await _repository.activateUser(userId, token);
      if (response['status'] != 'success') {
        return apiErrorMessage(response, 'Could not activate the account');
      }
      await loadLeads();
      return null;
    } catch (error) {
      return error.toString();
    } finally {
      busyLeadId.value = null;
    }
  }

  /// Adds a product tag; returns (error, newTagId).
  Future<(String?, int?)> createTag(String name) async {
    final token = _token;
    if (token == null) {
      return ('Your login session is missing an access token.', null);
    }
    try {
      final response = await _repository.createTag(name, token);
      if (response['status'] != 'success') {
        return (apiErrorMessage(response, 'Could not add the tag'), null);
      }
      final data = response['data'];
      final id = data is Map ? _int(data['id'], 0) : 0;
      await loadTags();
      return (null, id == 0 ? null : id);
    } catch (error) {
      return (error.toString(), null);
    }
  }

  /// Lead detail with the activity timeline (GET /leads/{id}).
  Future<List<LeadActivityModel>> loadActivities(int id) async {
    final token = _token;
    if (token == null) return const [];
    try {
      final response = await _repository.getLead(id, token);
      final data = response['data'];
      final list = data is Map ? data['activities'] : null;
      if (list is! List) return const [];
      return list
          .whereType<Map>()
          .map((e) => LeadActivityModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> _afterWrite() async {
    await Future.wait([loadLeads(), loadStats()]);
  }
}

int _int(dynamic value, int fallback) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? fallback;
