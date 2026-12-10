import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../api_providers/api_manager.dart';
import '../../../../common/Color.dart';
import '../../../../services/auth_service.dart';
import '../model/support_ticket_admin_model.dart';
import '../repository/support_ticket_admin_repository.dart';

/// Support Tickets — mirrors `/admin-panel/support-tickets`. The API returns
/// every ticket at once, so the status filter, counts and search run on the
/// loaded list, as on the web.
class SupportTicketAdminController extends GetxController {
  SupportTicketAdminController({
    required SupportTicketAdminRepository repository,
    required AuthService authService,
  }) : _repository = repository,
       _authService = authService;

  factory SupportTicketAdminController.create() => SupportTicketAdminController(
    repository: SupportTicketAdminRepository(APIManager()),
    authService: Get.find<AuthService>(),
  );

  final SupportTicketAdminRepository _repository;
  final AuthService _authService;

  final tickets = <SupportTicketAdminModel>[].obs;
  final filterStatus = ''.obs;
  final searchQuery = ''.obs;
  final searchController = TextEditingController();
  final isLoading = false.obs;
  final isSaving = false.obs;
  final errorMessage = RxnString();
  bool _loaded = false;

  // Manage Sheet state (owned by controller to uphold strict GetX rules)
  final managingTicket = Rxn<SupportTicketAdminModel>();
  final statusToUpdate = 'open'.obs;
  final adminNoteController = TextEditingController();

  int countFor(String status) => status.isEmpty
      ? tickets.length
      : tickets
            .where((t) => t.status.toLowerCase() == status.toLowerCase())
            .length;

  List<SupportTicketAdminModel> get visible {
    final status = filterStatus.value.toLowerCase();
    final query = searchQuery.value.trim().toLowerCase();
    return tickets.where((t) {
      if (status.isNotEmpty && t.status.toLowerCase() != status) return false;
      if (query.isEmpty) return true;
      return '#${t.id} ${t.title} ${t.userName} ${t.userEmail} ${t.userPhone} '
              '${t.supportType} ${t.orderId} ${t.description}'
          .toLowerCase()
          .contains(query);
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(
      () => searchQuery.value = searchController.text,
    );
  }

  @override
  void onClose() {
    searchController.dispose();
    adminNoteController.dispose();
    super.onClose();
  }

  void ensureLoaded() {
    if (_loaded) return;
    _loaded = true;
    load();
  }

  String? get _token {
    final token = _authService.currentUser.value.token;
    return token == null || token.isEmpty ? null : token;
  }

  Future<void> load() async {
    final token = _token;
    if (token == null) {
      errorMessage.value = 'Your login session is missing an access token.';
      return;
    }
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final response = await _repository.getAll(token);
      if (response is! Map || response['success'] != true) {
        throw FormatException(
          response is Map
              ? response['message']?.toString() ?? 'Could not load tickets.'
              : 'Unexpected API response.',
        );
      }
      final data = response['data'];
      final list = data is List ? data : (data is Map ? data['data'] : null);
      tickets.assignAll(
        (list is List ? list : const []).whereType<Map>().map(
          (e) => SupportTicketAdminModel.fromJson(Map<String, dynamic>.from(e)),
        ),
      );
    } catch (error) {
      errorMessage.value = error.toString().replaceFirst(
        'FormatException: ',
        '',
      );
    } finally {
      isLoading.value = false;
    }
  }

  void setFilter(String status) => filterStatus.value = status;

  void prepareManage(SupportTicketAdminModel ticket) {
    managingTicket.value = ticket;
    final current = ticket.status.toLowerCase();
    statusToUpdate.value = SupportTicketAdminModel.statuses.contains(current)
        ? current
        : 'open';
    adminNoteController.text = ticket.adminNote;
  }

  Future<bool> saveTicketStatus() async {
    final ticket = managingTicket.value;
    if (ticket == null) return false;

    final error = await changeStatus(
      ticket,
      statusToUpdate.value,
      adminNoteController.text,
    );

    if (error != null) {
      showTicketSnack(error, error: true);
      return false;
    }

    showTicketSnack(
      'Ticket #${ticket.id} updated to ${SupportTicketAdminModel.label(statusToUpdate.value)}',
    );
    return true;
  }

  /// Returns null on success, otherwise the message to show.
  Future<String?> changeStatus(
    SupportTicketAdminModel ticket,
    String status,
    String adminNote,
  ) async {
    final token = _token;
    if (token == null) return 'Your login session is missing an access token.';
    isSaving.value = true;
    try {
      final response = await _repository.changeStatus(
        ticket.id,
        status: status,
        adminNote: adminNote.trim().isEmpty ? null : adminNote.trim(),
        token: token,
      );
      if (response['success'] != true) {
        return response['message']?.toString() ?? 'Failed to update ticket.';
      }
      await load();
      return null;
    } catch (error) {
      return error.toString();
    } finally {
      isSaving.value = false;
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

  Future<void> makePhoneCall(String phone) async {
    final clean = phone.replaceAll(RegExp(r'[^\d+]'), '');
    if (clean.isEmpty) return;
    final uri = Uri.parse('tel:$clean');
    await launchTicketUri(uri);
  }

  Future<void> openWhatsApp(String phone) async {
    var digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return;
    if (digits.startsWith('0')) digits = '88$digits';
    final uri = Uri.parse('https://wa.me/$digits');
    await launchTicketUri(uri);
  }

  Future<void> launchTicketUri(Uri uri) async {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // fall through
    }
    showTicketSnack('Could not open $uri', error: true);
  }

  void showTicketSnack(String message, {bool error = false}) {
    Get.rawSnackbar(
      messageText: Row(
        children: [
          Icon(
            error
                ? Icons.error_outline_rounded
                : Icons.check_circle_outline_rounded,
            color: error ? AppColors.redTextColor : AppColors.primaryColor,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: AppColors.homeTextColor1,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
      backgroundColor: error
          ? const Color(0xFF2D151B)
          : const Color(0xFF0F1B2B),
      borderColor: error
          ? AppColors.redTextColor.withValues(alpha: 0.5)
          : AppColors.primaryColor.withValues(alpha: 0.5),
      borderWidth: 1,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 3),
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
