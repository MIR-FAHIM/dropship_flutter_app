import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../../services/auth_service.dart';
import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/bangla.dart';
import '../../common/mobile_payment.dart';
import '../../common/paged_rows.dart';
import '../model/pay_method.dart';
import '../model/wallet.dart';
import '../repository/money_dropshipper_repository.dart';

/// Payments: the wallet's statement, and adding money to it.
class PaymentsController extends GetxController {
  PaymentsController(this._repository, this.root);

  final MoneyDropshipperRepository _repository;
  final RootDropshipperController root;

  static const leastRecharge = 10;
  static const quickAmounts = [500, 1000, 2000, 5000];

  final wallet = Rxn<Wallet>();
  final recharges = <Recharge>[].obs;

  late final transactions = PagedRows<WalletTransaction>(
    fetch: (page) async {
      final reply = await _repository.transactions(_userId, page: page);
      if (reply.ok && !isClosed) wallet.value = Wallet.fromJson(reply.dataMap);
      return reply;
    },
    page: (reply) => asMap(reply.dataMap['items']),
    parse: WalletTransaction.fromJson,
    idOf: (item) => item.id,
    failed: 'লেনদেন আনা যায়নি।',
  );

  final amountField = TextEditingController(text: '1000');

  /// The amount in the box, for the text above our bKash number.
  final amount = Rxn<num>(1000);
  final payment = MobilePayment();
  final methods = PayMethod.basic.obs;

  /// The list came from the server, so its charge counts.
  bool _knowsCharges = false;

  PayMethod get method =>
      methods.firstWhereOrNull((m) => m.key == payment.method.value) ??
      methods.first;

  /// On top of the recharge, not in the wallet.
  num get charge => method.chargeOf(amount.value ?? 0);
  final sending = false.obs;
  final problem = ''.obs;

  String? _before;

  int get _userId => Get.find<AuthService>().currentUser.value.id ?? 0;

  @override
  void onInit() {
    super.onInit();
    amountField.addListener(() => amount.value = typedTaka(amountField.text));
    ever(root.path, _opened);
    _opened(root.path.value);
  }

  @override
  void onClose() {
    transactions.dispose();
    amountField.dispose();
    payment.dispose();
    super.onClose();
  }

  static bool owns(String path) =>
      path == DropshipperPaths.billing || path == '/app/billing';

  void _opened(String path) {
    final before = _before;
    _before = path;
    // Back from an order keeps the place.
    if (owns(path) && (before == null || !DropshipperPaths.isOrder(before))) {
      unawaited(load());
    }
  }

  Future<void> load() =>
      Future.wait([transactions.load(quiet: true), _loadRecharges()]);

  Future<void> _loadRecharges() async {
    final reply = await _repository.recharges();
    if (isClosed || !reply.ok) return;
    recharges.value = asRows(reply.data).map(Recharge.fromJson).toList();
  }

  void startRecharge() {
    root.tracker.track('wallet.recharge_open');
    problem.value = '';
    unawaited(_loadMethods());
  }

  Future<void> _loadMethods() async {
    final reply = await _repository.payMethods();
    if (isClosed || !reply.ok) return;
    final rows = asRows(reply.data).map(PayMethod.fromJson).toList();
    if (rows.isEmpty) return;
    methods.value = rows;
    _knowsCharges = true;
    // The chosen one was turned off.
    payment.method.value = method.key;
  }

  /// True when it waits for the admin.
  Future<bool> recharge() async {
    if (sending.value) return false;
    final amount = this.amount.value;
    final trx = payment.trx;
    problem.value = amount == null || amount < leastRecharge
        ? 'ন্যূনতম রিচার্জ পরিমাণ ৳$leastRecharge'
        : trx.isEmpty
        ? 'অনুগ্রহ করে Trx ID দিন'
        : '';
    if (problem.isNotEmpty) return false;

    sending.value = true;
    final reply = await _repository.recharge({
      'user_id': _userId,
      'amount': amount,
      ...payment.body,
      if (_knowsCharges) 'charge': charge,
    });
    if (isClosed) return false;
    await _loadRecharges();
    if (isClosed) return false;
    sending.value = false;
    // Saved, but the answer got lost.
    final arrived =
        (reply.offline || reply.status >= 500) &&
        recharges.any((r) => r.trx == trx && !r.isRejected);
    if (!reply.ok && !arrived) {
      problem.value = reply.problem('রিচার্জ রিকোয়েস্ট পাঠাতে সমস্যা হয়েছে');
      // An admin may have changed the charge or turned the method off.
      if (reply.status == 422) unawaited(_loadMethods());
      return false;
    }
    showLeadSnack(
      'রিচার্জ রিকোয়েস্ট পাঠানো হয়েছে। অ্যাডমিন যাচাই করলে ব্যালেন্সে যোগ হবে।',
    );
    payment.clear();
    payment.method.value = method.key;
    return true;
  }
}
