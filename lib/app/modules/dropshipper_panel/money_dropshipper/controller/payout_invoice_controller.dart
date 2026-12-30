import 'dart:async';

import 'package:get/get.dart';

import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../model/payout_invoice.dart';
import '../repository/money_dropshipper_repository.dart';

/// The open payout invoice.
class PayoutInvoiceController extends GetxController {
  PayoutInvoiceController(this._repository, this.root);

  final MoneyDropshipperRepository _repository;
  final RootDropshipperController root;

  final invoice = Rxn<PayoutInvoice>();
  final problem = ''.obs;

  String _id = '';
  int _request = 0;

  @override
  void onInit() {
    super.onInit();
    ever(root.path, _opened);
    _opened(root.path.value);
  }

  void _opened(String path) {
    final uri = Uri.parse(path);
    final id = uri.queryParameters['invoice'];
    if (uri.path != DropshipperPaths.payoutInvoices || id == null) return;
    if (id != _id) invoice.value = null;
    _id = id;
    unawaited(load());
  }

  Future<void> load() async {
    final request = ++_request;
    problem.value = '';
    final reply = await _repository.payoutInvoice(_id);
    if (isClosed || request != _request) return;
    if (reply.ok) {
      invoice.value = PayoutInvoice.fromJson(reply.dataMap);
    } else {
      problem.value = reply.status == 404
          ? 'ইনভয়েস পাওয়া যায়নি।'
          : reply.problem('ইনভয়েস আনা যায়নি।');
    }
  }
}
