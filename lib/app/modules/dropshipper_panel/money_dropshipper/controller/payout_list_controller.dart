import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/bangla.dart';
import '../../common/paged_rows.dart';
import '../model/payout_invoice.dart';
import '../repository/money_dropshipper_repository.dart';

/// Profit Payouts: every payment of ResellerBrain to this dropshipper.
class PayoutListController extends GetxController {
  PayoutListController(this._repository, this.root);

  final MoneyDropshipperRepository _repository;
  final RootDropshipperController root;

  static const filters = {
    '': 'সব স্ট্যাটাস',
    'paid': 'পরিশোধিত',
    'pending': 'পেমেন্ট বাকি',
    'cancelled': 'বাতিল',
  };

  final status = ''.obs;
  final search = ''.obs;
  final searchField = TextEditingController();
  final paidTotal = Rxn<num>();
  final pendingTotal = Rxn<num>();

  late final invoices = PagedRows<PayoutInvoice>(
    fetch: (page) async {
      final reply = await _repository.payoutInvoices({
        'page': '$page',
        if (status.isNotEmpty) 'status': status.value,
        if (search.isNotEmpty) 'search': search.value,
      });
      if (reply.ok && !isClosed) {
        final summary = asMap(reply.dataMap['summary']);
        paidTotal.value = asNumber(summary['paid_total']);
        pendingTotal.value = asNumber(summary['pending_total']);
      }
      return reply;
    },
    page: (reply) => asMap(reply.dataMap['invoices']),
    parse: PayoutInvoice.fromJson,
    idOf: (invoice) => invoice.id,
    failed: 'ইনভয়েস আনা যায়নি।',
  );

  Timer? _typing;
  String? _before;

  bool get hasFilter => status.isNotEmpty || search.isNotEmpty;

  @override
  void onInit() {
    super.onInit();
    ever(root.path, _opened);
    _opened(root.path.value);
  }

  @override
  void onClose() {
    _typing?.cancel();
    searchField.dispose();
    invoices.dispose();
    super.onClose();
  }

  void _opened(String path) {
    final before = _before;
    _before = path;
    if (path != DropshipperPaths.payoutInvoices) return;
    // Back from an invoice keeps the place.
    if (before == null || !before.startsWith(DropshipperPaths.payoutInvoices)) {
      unawaited(invoices.load(quiet: true));
    }
  }

  void chooseStatus(String value) {
    if (value == status.value) return;
    status.value = value;
    unawaited(invoices.load());
  }

  void typed(String text) {
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 400), () => submit(text));
  }

  void submit(String text) {
    _typing?.cancel();
    final wanted = latinDigits(text.trim());
    if (wanted == search.value) return;
    search.value = wanted;
    unawaited(invoices.load());
  }

  void clearFilters() {
    _typing?.cancel();
    searchField.clear();
    search.value = '';
    status.value = '';
    unawaited(invoices.load());
  }

  void open(PayoutInvoice invoice) {
    root.tracker.track('payout.invoice_view', subjectId: invoice.id);
    root.open(DropshipperPaths.payoutInvoice(invoice.id));
  }
}
