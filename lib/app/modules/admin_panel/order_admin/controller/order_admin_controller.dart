import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../api_providers/api_manager.dart';
import '../../../../common/Color.dart';
import '../../../../services/auth_service.dart';
import '../model/order_admin_model.dart';
import '../model/order_filter_option_model.dart';
import '../model/order_page_admin_model.dart';
import '../model/order_status_admin_model.dart';
import '../repository/order_admin_repository.dart';

/// Outcome of a status change, so the view can decide what dialog to show.
class StatusChangeResult {
  const StatusChangeResult({
    required this.success,
    this.code = '',
    this.message = '',
  });

  final bool success;
  final String code;
  final String message;

  bool get needsOverride => code == 'override_required';
}

class OrderAdminController extends GetxController {
  OrderAdminController({
    required OrderAdminRepository repository,
    required AuthService authService,
  }) : _repository = repository,
       _authService = authService;

  final OrderAdminRepository _repository;
  final AuthService _authService;

  static const cancelledStatusId = 7;
  static const completedStatusId = 9;

  final orders = <OrderAdminModel>[].obs;
  final statuses = <OrderStatusSummaryAdminModel>[].obs;
  final selectedStatusId = Rxn<int>();
  final paymentStage = 'all'.obs;
  final dateFrom = ''.obs;
  final dateTo = ''.obs;
  final datePresetLabel = ''.obs;
  final vendor = Rxn<OrderFilterOptionModel>();
  final dropshipper = Rxn<OrderFilterOptionModel>();
  final cancelledView = false.obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();
  final searchController = TextEditingController();
  final searchFocusNode = FocusNode();
  final scrollController = ScrollController();
  final overrideReasonController = TextEditingController();
  final searchQuery = ''.obs;
  final isSearchFocused = false.obs;
  final currentPage = 1.obs;
  final perPage = 20.obs;
  final lastPage = 1.obs;
  final totalOrders = 0.obs;
  final from = 0.obs;
  final to = 0.obs;
  final updatingOrderId = Rxn<int>();

  // Picker state.
  final vendorOptions = <OrderFilterOptionModel>[].obs;
  final vendorsLoading = false.obs;
  final vendorsError = RxnString();
  final dropshipperOptions = <OrderFilterOptionModel>[].obs;
  final dropshippersLoading = false.obs;
  final dropshippersError = RxnString();

  Timer? _searchDebounce;
  Timer? _dropshipperDebounce;
  int _requestGeneration = 0;
  int _dropshipperGeneration = 0;
  bool _statusLoaded = false;
  String _lastSearch = '';

  int get allStatusCount => statuses
      .where((status) => status.id != cancelledStatusId)
      .fold(0, (sum, status) => sum + status.ordersCount);

  String get title => cancelledView.value ? 'Cancelled orders' : 'Orders';

  String get countLabel {
    if (totalOrders.value == 0) return '0 orders';
    return 'Showing ${from.value}–${to.value} of ${totalOrders.value} orders';
  }

  /// Filters with a key the view can pass back to [clearFilter].
  List<(String, String)> get activeFilters => [
    if (vendor.value != null) ('vendor', 'Supplier: ${vendor.value!.title}'),
    if (dropshipper.value != null)
      ('dropshipper', 'Dropshipper: ${dropshipper.value!.title}'),
    if (dateFrom.value.isNotEmpty || dateTo.value.isNotEmpty)
      ('date', 'Date: ${dateDescription()}'),
    if (!cancelledView.value && paymentStage.value != 'all')
      ('payment', 'Payment: ${paymentStageLabel(paymentStage.value)}'),
    if (searchQuery.value.trim().isNotEmpty)
      ('search', 'Search: ${searchQuery.value.trim()}'),
  ];

  bool get hasFilters =>
      activeFilters.isNotEmpty ||
      (!cancelledView.value && selectedStatusId.value != null);

  String dateDescription() {
    if (datePresetLabel.value.isNotEmpty) return datePresetLabel.value;
    final f = dateFrom.value, t = dateTo.value;
    if (f.isNotEmpty && t.isNotEmpty) return f == t ? f : '$f – $t';
    if (f.isNotEmpty) return 'From $f';
    if (t.isNotEmpty) return 'Until $t';
    return 'Date';
  }

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(() {
      searchQuery.value = searchController.text;
      if (searchController.text.trim() == _lastSearch) return;
      _searchDebounce?.cancel();
      _searchDebounce = Timer(const Duration(milliseconds: 400), _reset);
    });
    searchFocusNode.addListener(() {
      isSearchFocused.value = searchFocusNode.hasFocus;
    });
    loadOrders();
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    _dropshipperDebounce?.cancel();
    searchController.dispose();
    searchFocusNode.dispose();
    scrollController.dispose();
    overrideReasonController.dispose();
    super.onClose();
  }

  String? get _token {
    final token = _authService.currentUser.value.token;
    return token == null || token.isEmpty ? null : token;
  }

  Future<void> refreshAll() {
    _statusLoaded = false;
    return loadOrders();
  }

  Future<void> loadOrders() async {
    final requestGeneration = ++_requestGeneration;
    final token = _token;
    if (token == null) {
      errorMessage.value = 'Your login session is missing an access token.';
      return;
    }

    isLoading.value = true;
    errorMessage.value = null;
    try {
      if (!_statusLoaded) await _loadStatuses(token);

      final filters = _buildFilters();
      _lastSearch = filters['search'] ?? '';
      final response = _responseMap(
        await _repository.getOrders(filters, token),
      );
      if (requestGeneration != _requestGeneration) return;
      if (response['status'] != 'success') {
        throw FormatException(
          response['message']?.toString() ?? 'Unable to load orders.',
        );
      }

      final page = OrderPageAdminModel.fromJson(response);
      orders.assignAll(page.orders);
      currentPage.value = page.currentPage;
      lastPage.value = page.lastPage < 1 ? 1 : page.lastPage;
      totalOrders.value = page.total;
      from.value = page.from;
      to.value = page.to;
    } catch (error) {
      if (requestGeneration == _requestGeneration) {
        errorMessage.value = _errorText(error);
      }
    } finally {
      if (requestGeneration == _requestGeneration) isLoading.value = false;
    }
  }

  Future<void> _loadStatuses(String token) async {
    final summaryResponse = _responseMap(
      await _repository.getStatusSummary(token),
    );
    if (summaryResponse['status'] != 'success' ||
        summaryResponse['data'] is! List) {
      throw FormatException(
        summaryResponse['message']?.toString() ??
            'Unable to load order statuses.',
      );
    }
    statuses.assignAll(
      (summaryResponse['data'] as List)
          .whereType<Map>()
          .map(
            (item) => OrderStatusSummaryAdminModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .where((status) => status.isActive),
    );
    _statusLoaded = true;
  }

  Map<String, String> _buildFilters() {
    final filters = <String, String>{
      'page': '${currentPage.value}',
      'per_page': '${perPage.value}',
    };
    final query = searchQuery.value.trim();
    if (query.isNotEmpty) filters['search'] = query;
    if (cancelledView.value) {
      filters['cancelled'] = 'only';
    } else {
      final statusId = selectedStatusId.value;
      if (statusId != null) filters['status'] = '$statusId';
      if (paymentStage.value != 'all') {
        filters['payment_stage'] = paymentStage.value;
      }
    }
    if (vendor.value != null) filters['vendor_id'] = '${vendor.value!.id}';
    if (dropshipper.value != null) {
      filters['dropshipper_id'] = '${dropshipper.value!.id}';
    }
    if (dateFrom.value.isNotEmpty) filters['date_from'] = dateFrom.value;
    if (dateTo.value.isNotEmpty) filters['date_to'] = dateTo.value;
    return filters;
  }

  /// Any filter change goes back to page 1 and the top of the list.
  void _reset() {
    currentPage.value = 1;
    if (scrollController.hasClients) scrollController.jumpTo(0);
    loadOrders();
  }

  void clearSearch() {
    _searchDebounce?.cancel();
    searchController.clear();
    searchQuery.value = '';
    searchFocusNode.unfocus();
    _reset();
  }

  void selectStatus(int? statusId) {
    if (statusId == cancelledStatusId) {
      openCancelledView(true);
      return;
    }
    selectedStatusId.value = statusId;
    _reset();
  }

  void openCancelledView(bool value) {
    if (cancelledView.value == value) return;
    cancelledView.value = value;
    selectedStatusId.value = null;
    paymentStage.value = 'all';
    _reset();
  }

  void selectPaymentStage(String stage) {
    paymentStage.value = stage;
    _reset();
  }

  void setDateRange(String fromDate, String toDate, {String label = ''}) {
    dateFrom.value = fromDate;
    dateTo.value = toDate;
    datePresetLabel.value = label;
    _reset();
  }

  void selectVendor(OrderFilterOptionModel? value) {
    vendor.value = value;
    _reset();
  }

  void selectDropshipper(OrderFilterOptionModel? value) {
    dropshipper.value = value;
    _reset();
  }

  void clearFilter(String key) {
    switch (key) {
      case 'vendor':
        vendor.value = null;
      case 'dropshipper':
        dropshipper.value = null;
      case 'date':
        dateFrom.value = '';
        dateTo.value = '';
        datePresetLabel.value = '';
      case 'payment':
        paymentStage.value = 'all';
      case 'search':
        clearSearch();
        return;
    }
    _reset();
  }

  void clearAllFilters() {
    selectedStatusId.value = null;
    paymentStage.value = 'all';
    dateFrom.value = '';
    dateTo.value = '';
    datePresetLabel.value = '';
    vendor.value = null;
    dropshipper.value = null;
    _searchDebounce?.cancel();
    searchController.clear();
    searchQuery.value = '';
    _reset();
  }

  void changePage(int page) {
    if (page < 1 || page > lastPage.value || page == currentPage.value) return;
    currentPage.value = page;
    if (scrollController.hasClients) scrollController.jumpTo(0);
    loadOrders();
  }

  void changePerPage(int value) {
    if (value == perPage.value) return;
    perPage.value = value;
    _reset();
  }

  // ---- Pickers -----------------------------------------------------------

  Future<void> loadVendors({bool force = false}) async {
    if (vendorsLoading.value || (vendorOptions.isNotEmpty && !force)) return;
    final token = _token;
    if (token == null) return;
    vendorsLoading.value = true;
    vendorsError.value = null;
    try {
      final response = await _repository.getVendors(token);
      vendorOptions.assignAll(
        extractDataList(response).map(OrderFilterOptionModel.fromVendorJson),
      );
    } catch (error) {
      vendorsError.value = _errorText(error);
    } finally {
      vendorsLoading.value = false;
    }
  }

  void searchDropshippers(String term, {bool immediate = false}) {
    _dropshipperDebounce?.cancel();
    if (immediate) {
      _fetchDropshippers(term);
    } else {
      _dropshipperDebounce = Timer(
        const Duration(milliseconds: 400),
        () => _fetchDropshippers(term),
      );
    }
  }

  Future<void> _fetchDropshippers(String term) async {
    final generation = ++_dropshipperGeneration;
    final token = _token;
    if (token == null) return;
    dropshippersLoading.value = true;
    dropshippersError.value = null;
    try {
      final response = await _repository.getDropshippers(term, token);
      if (generation != _dropshipperGeneration) return;
      dropshipperOptions.assignAll(
        extractDataList(
          response,
        ).map(OrderFilterOptionModel.fromDropshipperJson),
      );
    } catch (error) {
      if (generation == _dropshipperGeneration) {
        dropshippersError.value = _errorText(error);
      }
    } finally {
      if (generation == _dropshipperGeneration) {
        dropshippersLoading.value = false;
      }
    }
  }

  // ---- Status change -----------------------------------------------------

  Future<StatusChangeResult> changeStatus(
    OrderAdminModel order,
    int statusId, {
    String? overrideReason,
    String? note,
  }) async {
    final token = _token;
    if (token == null) {
      return const StatusChangeResult(
        success: false,
        message: 'Your login session is missing an access token.',
      );
    }
    updatingOrderId.value = order.id;
    try {
      final userId = _authService.currentUser.value.id;
      final response = await _repository.updateStatus(order.id, {
        'status_id': '$statusId',
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
        if (userId != null) 'changed_by': '$userId',
        if (overrideReason != null && overrideReason.trim().isNotEmpty)
          'override_reason': overrideReason.trim(),
      }, token);
      if (response['status'] == 'success') {
        _statusLoaded = false;
        await loadOrders();
        return StatusChangeResult(
          success: true,
          message: response['message']?.toString() ?? 'Status updated',
        );
      }
      final errors = response['errors'];
      return StatusChangeResult(
        success: false,
        code: errors is Map ? (errors['code']?.toString() ?? '') : '',
        message:
            response['message']?.toString() ?? 'Unable to change the status.',
      );
    } catch (error) {
      return StatusChangeResult(success: false, message: _errorText(error));
    } finally {
      updatingOrderId.value = null;
    }
  }

  void copyText(String text, String label) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    Clipboard.setData(ClipboardData(text: trimmed));
    Get.rawSnackbar(
      titleText: Text(
        'Copied to Clipboard'.tr,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
      ),
      messageText: Text(
        '$label: "$trimmed"',
        style: TextStyle(color: AppColors.homeTextColor2, fontSize: 12),
      ),
      backgroundColor: const Color(0xFF142030),
      borderColor: AppColors.primaryColor.withValues(alpha: 0.35),
      borderWidth: 1.2,
      borderRadius: 14,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
      icon: Icon(
        Icons.check_circle_rounded,
        color: AppColors.primaryColor,
        size: 24,
      ),
    );
  }

  Future<void> makePhoneCall(String phone) async {
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (cleanPhone.isEmpty) return;
    final uri = Uri.parse('tel:$cleanPhone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> openWhatsApp(String phone) async {
    var digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('880')) digits = digits.substring(2);
    if (digits.length == 10 && digits.startsWith('1')) digits = '0$digits';
    final uri = Uri.parse('https://wa.me/88$digits');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Map<String, dynamic> _responseMap(dynamic response) {
    if (response is! Map) {
      throw const FormatException('Unexpected API response.');
    }
    return Map<String, dynamic>.from(response);
  }

  String _errorText(Object error) {
    final text = error.toString();
    return text
        .replaceFirst('FormatException: ', '')
        .replaceFirst('Exception: ', '');
  }

  factory OrderAdminController.create() {
    return OrderAdminController(
      repository: OrderAdminRepository(APIManager()),
      authService: Get.find<AuthService>(),
    );
  }
}

String paymentStageLabel(String value) => switch (value) {
  'all' => 'All',
  'not_delivered' => 'Not delivered',
  'carrybee_pending' => 'CarryBee pending',
  'dropshipper_pending' => 'Dropshipper pending',
  'supplier_pending' => 'Supplier pending',
  'completed' => 'Completed',
  'returning' => 'Returning',
  _ => value,
};
