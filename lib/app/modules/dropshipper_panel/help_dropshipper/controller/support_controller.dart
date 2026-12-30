import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../../services/auth_service.dart';
import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../orders_dropshipper/model/dropship_order.dart';
import '../model/support_ticket.dart';
import '../repository/help_dropshipper_repository.dart';

/// Support Ticket: send one, see the answers.
class SupportController extends GetxController {
  SupportController(this._repository, this.root);

  final HelpDropshipperRepository _repository;
  final RootDropshipperController root;

  /// Null until they were loaded once.
  final tickets = Rxn<List<SupportTicket>>();
  final loading = true.obs;
  final loadProblem = ''.obs;
  final status = ''.obs;

  final orders = <DropshipOrder>[].obs;

  final orderId = RxnInt();
  final type = 'order'.obs;
  final titleField = TextEditingController();
  final textField = TextEditingController();
  final sending = false.obs;
  final problem = ''.obs;

  /// The text of the ticket that is open in the sheet.
  final editField = TextEditingController();
  final saving = false.obs;
  final editProblem = ''.obs;

  int get _userId => Get.find<AuthService>().currentUser.value.id ?? 0;

  List<SupportTicket> get visible => [
    for (final ticket in tickets.value ?? const <SupportTicket>[])
      if (status.isEmpty || ticket.status == status.value) ticket,
  ];

  int? count([String? status]) => tickets.value
      ?.where((ticket) => status == null || ticket.status == status)
      .length;

  @override
  void onInit() {
    super.onInit();
    ever(root.path, _opened);
    _opened(root.path.value);
  }

  @override
  void onClose() {
    titleField.dispose();
    textField.dispose();
    editField.dispose();
    super.onClose();
  }

  void _opened(String path) {
    if (path != DropshipperPaths.support) return;
    problem.value = '';
    unawaited(load());
  }

  Future<void> load() => Future.wait([_loadTickets(), _loadOrders()]);

  Future<void> _loadTickets() async {
    final reply = await _repository.tickets(_userId);
    if (isClosed) return;
    loading.value = false;
    loadProblem.value = reply.ok
        ? ''
        : reply.problem('Failed to load your tickets.');
    if (reply.ok) tickets.value = SupportTicket.list(reply.data);
  }

  /// Only to choose from, so a problem here is not shown.
  Future<void> _loadOrders() async {
    final reply = await _repository.orders(_userId);
    if (isClosed || !reply.ok) return;
    final rows = asRows(reply.data).map(DropshipOrder.fromJson).toList();
    orders.value = rows;
    if (!rows.any((order) => order.id == orderId.value)) orderId.value = null;
  }

  Future<void> submit() async {
    if (sending.value) return;
    final title = titleField.text.trim();
    final text = textField.text.trim();
    problem.value = title.isEmpty || text.isEmpty
        ? 'Title and description are required.'
        : '';
    if (problem.isNotEmpty) return;

    sending.value = true;
    final before = tickets.value?.map((ticket) => ticket.id).toSet();
    final reply = await _repository.addTicket({
      'user_id': _userId,
      if (orderId.value != null) 'order_id': orderId.value,
      'support_type': type.value,
      'title': title,
      'description': text,
    });
    if (isClosed) return;
    await _loadTickets();
    if (isClosed) return;
    sending.value = false;
    // Saved, but the answer got lost: sending again would make a second one.
    final arrived =
        !reply.ok &&
        before != null &&
        tickets.value!.any(
          (ticket) =>
              !before.contains(ticket.id) &&
              ticket.title == title &&
              ticket.description == text,
        );
    if (!reply.ok && !arrived) {
      problem.value = reply.problem('Failed to submit ticket.');
      return;
    }
    titleField.clear();
    textField.clear();
    orderId.value = null;
    type.value = 'order';
    status.value = '';
    showLeadSnack('Ticket submitted successfully.');
  }

  void startEdit(SupportTicket ticket) {
    editField.text = ticket.description;
    editProblem.value = '';
  }

  /// True when it was saved.
  Future<bool> saveEdit(SupportTicket ticket) async {
    if (saving.value) return false;
    final text = editField.text.trim();
    editProblem.value = text.isEmpty ? 'Description is required.' : '';
    if (text.isEmpty) return false;
    saving.value = true;
    final reply = await _repository.editTicket(ticket.id, text);
    if (isClosed) return false;
    saving.value = false;
    if (!reply.ok) {
      editProblem.value = reply.problem('Failed to update ticket.');
      return false;
    }
    root.tracker.track('support.ticket_edit', subjectId: ticket.id);
    showLeadSnack('Ticket updated successfully.');
    unawaited(_loadTickets());
    return true;
  }
}
