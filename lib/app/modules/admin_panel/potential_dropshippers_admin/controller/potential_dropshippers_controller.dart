import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../services/auth_service.dart';
import '../model/potential_person.dart';
import '../model/potential_text.dart';
import '../repository/potential_dropshippers_repository.dart';

/// The server answered and said no; [message] is what it said.
class _Refused implements Exception {
  const _Refused(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Admin → Potential Dropshippers, the same page as the web: people who may
/// sell soon, to bring to a campaign or professional marketing. The filters
/// and the search run on the loaded list.
class PotentialDropshippersController extends GetxController {
  PotentialDropshippersController({
    required PotentialDropshippersRepository repository,
    required AuthService authService,
  }) : _repository = repository,
       _authService = authService;

  factory PotentialDropshippersController.create() =>
      PotentialDropshippersController(
        repository: PotentialDropshippersRepository(),
        authService: Get.find<AuthService>(),
      );

  final PotentialDropshippersRepository _repository;
  final AuthService _authService;

  final people = <PotentialPerson>[].obs;
  final rules = Rxn<PotentialRules>();
  final filter = const PotentialFilter().obs;
  final search = ''.obs;
  final searchController = TextEditingController();
  final isLoading = false.obs;
  final errorMessage = RxnString();

  /// People whose change is being saved.
  final saving = <int>{}.obs;

  // Only the answer to the newest request is shown.
  int _request = 0;

  List<PotentialPerson> get open => people.where((p) => !p.isPutAway).toList();

  List<PotentialPerson> get visible =>
      people.where((p) => filter.value.matches(p, search.value)).toList();

  bool get isFiltered =>
      !filter.value.isEmpty || search.value.trim().isNotEmpty;

  bool isOnList(int userId) => people.any((p) => p.id == userId && !p.isPutAway);

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(() => search.value = searchController.text);
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  void toggleStage(String stage) => filter.value = filter.value.copyWith(
    stage: filter.value.stage == stage ? '' : stage,
  );

  void clearFilters() {
    filter.value = const PotentialFilter();
    searchController.clear();
  }

  /// Sends one request; returns its `data`, or throws when it was refused.
  Future<Object?> _ask(
    Future<Map<String, dynamic>> Function(String token) request,
  ) async {
    final token = _authService.currentUser.value.token;
    if (token == null || token.isEmpty) {
      throw const _Refused('Your login session is missing an access token.');
    }
    final response = await request(token);
    if (response['status'] != 'success') {
      throw _Refused(
        response['message']?.toString() ?? 'Something went wrong. Try again.',
      );
    }
    return response['data'];
  }

  Future<void> load() async {
    final request = ++_request;
    isLoading.value = true;
    try {
      final data = await _ask(_repository.getPeople);
      if (request != _request) return;
      if (data is! Map) throw const _Refused('Could not load the list.');
      people.assignAll(
        (data['people'] as List? ?? const []).whereType<Map>().map(
          (e) => PotentialPerson.fromJson(Map<String, dynamic>.from(e)),
        ),
      );
      final r = data['rules'];
      if (r is Map) {
        rules.value = PotentialRules.fromJson(Map<String, dynamic>.from(r));
      }
      errorMessage.value = null;
    } catch (error) {
      if (request == _request) {
        errorMessage.value = error is TimeoutException
            ? 'The server took too long to answer.'
            : '$error';
      }
    } finally {
      if (request == _request) isLoading.value = false;
    }
  }

  // A request that broke off may still have been done by the server.
  String _writeError(Object error) => error is TimeoutException
      ? 'The server did not answer. Refresh and check before you try again.'
      : '$error';

  /// Saves status, note, follow_up_on or added, then loads the list again,
  /// because the server works out the order and who stays on it.
  /// Returns null on success, otherwise the message to show.
  Future<String?> save(int userId, Map<String, dynamic> changes) async {
    if (!saving.add(userId)) return 'Still saving the last change.';
    try {
      await _ask((token) => _repository.update(userId, changes, token));
      await load();
      return null;
    } catch (error) {
      return _writeError(error);
    } finally {
      saving.remove(userId);
    }
  }

  Future<List<DropshipperToAdd>> findDropshippers(String text) async {
    final data = await _ask(
      (token) => _repository.searchDropshippers(text, token),
    );
    return (data as List? ?? const [])
        .whereType<Map>()
        .map((e) => DropshipperToAdd.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<PotentialProduct>> findProducts(String text) async {
    final data = await _ask((token) => _repository.searchProducts(text, token));
    return (data is Map ? data['data'] as List? ?? const [] : const [])
        .whereType<Map>()
        .map((e) => PotentialProduct.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// Returns null on success, otherwise the message to show.
  Future<String?> inviteToMarketing(PotentialPerson person, String text) async {
    try {
      await _ask(
        (token) => _repository.inviteToMarketing(person.id, text, token),
      );
      unawaited(load());
      return null;
    } catch (error) {
      return _writeError(error);
    }
  }

  int? _campaignRowId(Object? data, int userId) {
    if (data is! Map) return null;
    for (final row in data['dropshippers'] as List? ?? const []) {
      if (row is Map && '${row['user_id']}' == '$userId') {
        return int.tryParse('${row['id']}');
      }
    }
    return null;
  }

  /// Puts the product on their dashboard, then notifies them. [error]: nothing
  /// was done. [warning]: it is on their dashboard, but something after failed.
  Future<({String? error, String? warning})> inviteToCampaign(
    PotentialPerson person,
    PotentialProduct product,
  ) async {
    final Object? added;
    try {
      added = await _ask(
        (token) => _repository.addToCampaign(product.id, person.id, token),
      );
    } catch (error) {
      return (error: _writeError(error), warning: null);
    }

    String? warning;
    final rowId = _campaignRowId(added, person.id);
    if (rowId == null) {
      // Without the row id the server would message the whole campaign.
      warning = 'Added to their dashboard, but the notification was not sent.';
    } else {
      try {
        await _ask(
          (token) => _repository.sendCampaign(product.id, rowId, token),
        );
      } catch (error) {
        warning = error is _Refused
            ? 'Added to their dashboard, but the notification was not sent.'
            : 'Added to their dashboard, but the notification may not have been sent.';
      }
    }

    final statusError = await markContacted(person);
    if (person.status != 'new') unawaited(load());
    return (error: null, warning: warning ?? statusError);
  }

  /// A new person becomes "Contacted" once an invitation or WhatsApp was used.
  /// Returns null when saved or not needed, otherwise the message to show.
  Future<String?> markContacted(PotentialPerson person) async {
    if (person.status != 'new') return null;
    final error = await save(person.id, {'status': 'contacted'});
    return error == null
        ? null
        : 'Could not set the status to Contacted. $error';
  }
}
