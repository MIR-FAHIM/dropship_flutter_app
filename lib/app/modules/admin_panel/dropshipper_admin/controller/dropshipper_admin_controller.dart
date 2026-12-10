import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../api_providers/api_manager.dart';
import '../../../../services/auth_service.dart';
import '../model/dropshipper_admin_model.dart';
import '../model/dropshipper_page_admin_model.dart';
import '../repository/dropshipper_admin_repository.dart';

enum DropshipperAdminFilter { all, active, topSellers, hasBalance, banned }

class DropshipperAdminController extends GetxController {
  DropshipperAdminController({
    required DropshipperAdminRepository repository,
    required AuthService authService,
  }) : _repository = repository,
       _authService = authService;

  final DropshipperAdminRepository _repository;
  final AuthService _authService;

  final dropshippers = <DropshipperAdminModel>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final errorMessage = RxnString();
  final searchController = TextEditingController();
  final searchFocusNode = FocusNode();
  final searchQuery = ''.obs;
  final isSearchFocused = false.obs;
  final activeFilter = DropshipperAdminFilter.all.obs;

  /// Server filter `inactive=1`: no order and no product click in 30 days.
  final inactiveOnly = false.obs;

  /// Server total for the current search / inactive filter.
  final totalCount = 0.obs;

  /// User id whose ban status is being changed.
  final banUpdatingId = RxnInt();

  int _currentPage = 0;
  int _lastPage = 1;
  int total = 0;
  int _requestGeneration = 0;
  Timer? _searchDebounce;
  String _appliedSearch = '';

  bool get hasMore => _currentPage < _lastPage;

  List<DropshipperAdminModel> get filteredDropshippers {
    Iterable<DropshipperAdminModel> result = dropshippers;
    switch (activeFilter.value) {
      case DropshipperAdminFilter.active:
        result = result.where((user) => !user.banned);
        break;
      case DropshipperAdminFilter.topSellers:
        result = result.where((user) => user.totalOrderCount > 0);
        break;
      case DropshipperAdminFilter.hasBalance:
        result = result.where((user) => user.balance > 0);
        break;
      case DropshipperAdminFilter.banned:
        result = result.where((user) => user.banned);
        break;
      case DropshipperAdminFilter.all:
        break;
    }

    // Search runs on the server (name, email, phone, business name), like
    // the web page, so the chips only narrow the rows already loaded.
    return result.toList(growable: false);
  }

  String get filterLabel {
    switch (activeFilter.value) {
      case DropshipperAdminFilter.active:
        return 'Active Partners'.tr;
      case DropshipperAdminFilter.topSellers:
        return 'Top Sellers'.tr;
      case DropshipperAdminFilter.hasBalance:
        return 'With Balance'.tr;
      case DropshipperAdminFilter.banned:
        return 'Restricted Accounts'.tr;
      case DropshipperAdminFilter.all:
        return 'All Dropshippers'.tr;
    }
  }

  int countForFilter(DropshipperAdminFilter filter) {
    switch (filter) {
      case DropshipperAdminFilter.active:
        return dropshippers.where((user) => !user.banned).length;
      case DropshipperAdminFilter.topSellers:
        return dropshippers.where((user) => user.totalOrderCount > 0).length;
      case DropshipperAdminFilter.hasBalance:
        return dropshippers.where((user) => user.balance > 0).length;
      case DropshipperAdminFilter.banned:
        return dropshippers.where((user) => user.banned).length;
      case DropshipperAdminFilter.all:
        return dropshippers.length;
    }
  }

  void selectFilter(DropshipperAdminFilter filter) {
    activeFilter.value = filter;
  }

  void clearSearch() {
    searchController.clear();
    searchFocusNode.unfocus();
    _searchDebounce?.cancel();
    if (_appliedSearch.isNotEmpty) loadDropshippers();
  }

  void toggleInactiveOnly() {
    inactiveOnly.value = !inactiveOnly.value;
    loadDropshippers();
  }

  /// Bans an active user or reactivates a banned one. Returns null on
  /// success, otherwise the message to show.
  Future<String?> toggleBan(DropshipperAdminModel user) async {
    final token = _authService.currentUser.value.token;
    if (token == null || token.isEmpty) {
      return 'Your login session is missing an access token.';
    }
    if (banUpdatingId.value != null) return null;
    banUpdatingId.value = user.id;
    try {
      final response = await _repository.setBanned(
        user.id,
        banned: !user.banned,
        token: token,
      );
      if (response['status'] != 'success') {
        final errors = response['errors'];
        return (errors is Map ? errors['error']?.toString() : null) ??
            response['message']?.toString() ??
            'Could not change the status.';
      }
      final data = response['data'];
      final banned = data is Map && data.containsKey('banned')
          ? DropshipperAdminModel.fromJson(
              Map<String, dynamic>.from(data),
            ).banned
          : !user.banned;
      final index = dropshippers.indexWhere((d) => d.id == user.id);
      if (index != -1) {
        dropshippers[index] = dropshippers[index].copyWithBanned(banned);
      }
      return null;
    } catch (error) {
      return error.toString();
    } finally {
      banUpdatingId.value = null;
    }
  }

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(() {
      searchQuery.value = searchController.text;
      if (searchController.text.trim() == _appliedSearch) return;
      _searchDebounce?.cancel();
      _searchDebounce = Timer(
        const Duration(milliseconds: 450),
        loadDropshippers,
      );
    });
    searchFocusNode.addListener(() {
      isSearchFocused.value = searchFocusNode.hasFocus;
    });
    loadDropshippers();
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    searchController.dispose();
    searchFocusNode.dispose();
    super.onClose();
  }

  Future<void> loadDropshippers() async {
    final generation = ++_requestGeneration;
    final token = _authService.currentUser.value.token;
    if (token == null || token.isEmpty) {
      errorMessage.value = 'Your login session is missing an access token.';
      return;
    }

    _searchDebounce?.cancel();
    _appliedSearch = searchController.text.trim();
    isLoading.value = true;
    isLoadingMore.value = false;
    errorMessage.value = null;
    _currentPage = 0;
    _lastPage = 1;
    try {
      final response = _responseMap(
        await _repository.getDropshippers(
          1,
          token,
          search: _appliedSearch,
          inactiveOnly: inactiveOnly.value,
        ),
      );
      if (generation != _requestGeneration) return;
      if (response['status'] != 'success') {
        throw FormatException(
          response['message']?.toString() ?? 'Unable to load dropshippers.',
        );
      }

      final page = DropshipperPageAdminModel.fromJson(response);
      dropshippers.assignAll(page.dropshippers);
      _currentPage = page.currentPage;
      _lastPage = page.lastPage;
      total = page.total;
      totalCount.value = page.total;
    } catch (error) {
      if (generation == _requestGeneration) {
        errorMessage.value = error.toString();
      }
    } finally {
      if (generation == _requestGeneration) isLoading.value = false;
    }
  }

  Future<void> loadMore() async {
    if (isLoading.value || isLoadingMore.value || _currentPage >= _lastPage) {
      return;
    }
    final token = _authService.currentUser.value.token;
    if (token == null || token.isEmpty) return;

    final generation = _requestGeneration;
    isLoadingMore.value = true;
    try {
      final response = _responseMap(
        await _repository.getDropshippers(
          _currentPage + 1,
          token,
          search: _appliedSearch,
          inactiveOnly: inactiveOnly.value,
        ),
      );
      // A new search or filter started while this page was loading.
      if (generation != _requestGeneration) return;
      if (response['status'] != 'success') {
        throw FormatException(
          response['message']?.toString() ??
              'Unable to load more dropshippers.',
        );
      }

      final page = DropshipperPageAdminModel.fromJson(response);
      dropshippers.addAll(page.dropshippers);
      _currentPage = page.currentPage;
      _lastPage = page.lastPage;
      total = page.total;
      totalCount.value = page.total;
    } catch (error) {
      if (generation == _requestGeneration) {
        errorMessage.value = error.toString();
      }
    } finally {
      if (generation == _requestGeneration) isLoadingMore.value = false;
    }
  }

  Map<String, dynamic> _responseMap(dynamic response) {
    if (response is! Map) {
      throw const FormatException('Unexpected API response.');
    }
    return Map<String, dynamic>.from(response);
  }

  factory DropshipperAdminController.create() {
    return DropshipperAdminController(
      repository: DropshipperAdminRepository(APIManager()),
      authService: Get.find<AuthService>(),
    );
  }
}
