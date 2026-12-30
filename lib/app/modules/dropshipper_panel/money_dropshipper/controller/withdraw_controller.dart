import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../../services/auth_service.dart';
import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/ask_first.dart';
import '../../common/bangla.dart';
import '../../products_dropshipper/model/product.dart' show taka;
import '../../profile_dropshipper/controller/payment_accounts_controller.dart';
import '../../profile_dropshipper/model/payment_account.dart';
import '../model/wallet.dart';
import '../repository/money_dropshipper_repository.dart';

class WithdrawController extends GetxController {
  WithdrawController(this._repository, this.root, this.saved);

  final MoneyDropshipperRepository _repository;
  final RootDropshipperController root;

  /// The dropshipper's payment accounts, shared with the Account page.
  final PaymentAccountsController saved;

  final wallet = Rxn<Wallet>();

  /// Null until it was loaded once.
  final history = Rxn<List<WithdrawRequest>>();
  final loading = true.obs;

  /// Why the wallet or the history could not be loaded.
  final loadProblem = ''.obs;

  final amountField = TextEditingController();
  final _accountId = RxnInt();
  final sending = false.obs;
  final problem = ''.obs;

  bool _asking = false;

  int? get _userId => Get.find<AuthService>().currentUser.value.id;

  /// The chosen account, or the first one.
  PaymentAccount? get account =>
      saved.accounts.firstWhereOrNull((a) => a.id == _accountId.value) ??
      saved.accounts.firstOrNull;

  @override
  void onInit() {
    super.onInit();
    ever(root.path, _opened);
    _opened(root.path.value);
  }

  @override
  void onClose() {
    amountField.dispose();
    super.onClose();
  }

  void _opened(String path) {
    if (path != DropshipperPaths.withdraw) return;
    problem.value = '';
    if (saved.failed.value) unawaited(saved.load());
    unawaited(load());
  }

  Future<void> load() async {
    final userId = _userId;
    if (userId == null) return;
    final (money, requests) = await (
      _repository.transactions(userId, perPage: 1),
      _repository.withdrawRequests(userId),
    ).wait;
    if (isClosed) return;
    loading.value = false;
    if (money.ok) wallet.value = Wallet.fromJson(money.dataMap);
    if (requests.ok) {
      history.value = asRows(
        requests.data,
      ).map(WithdrawRequest.fromJson).toList();
    }
    loadProblem.value = !money.ok
        ? money.problem('ব্যালেন্স আনা যায়নি।')
        : !requests.ok
        ? requests.problem('উইথড্র ইতিহাস আনা যায়নি।')
        : '';
  }

  void choose(PaymentAccount value) => _accountId.value = value.id;

  void takeAll() {
    final all = wallet.value?.available ?? 0;
    if (all > 0) amountField.text = '$all'.replaceFirst(RegExp(r'\.0$'), '');
  }

  Future<void> submit() async {
    if (sending.value || _asking) return;
    final available = wallet.value?.available;
    final target = account;
    final amount = typedTaka(amountField.text);
    problem.value = available == null || history.value == null
        ? 'আপনার ব্যালেন্স এখনো আনা যায়নি। পেজটি টেনে রিফ্রেশ করুন।'
        : amount == null || amount < 1
        ? 'সঠিক অ্যামাউন্ট লিখুন (কমপক্ষে ৳1)।'
        : target == null
        ? 'পেমেন্ট অ্যাকাউন্ট নির্বাচন করুন।'
        : amount > available
        ? 'আপনার উইথড্রযোগ্য ব্যালেন্সের বেশি টাকা তুলতে পারবেন না '
              '(সর্বোচ্চ ${taka(available)})।'
        : '';
    if (problem.isNotEmpty || amount == null || target == null) return;

    _asking = true;
    final yes = await askFirst(
      '${taka(amount)} উইথড্র করবেন?',
      text: 'টাকা যাবে: ${target.title} (${target.number})',
      yes: 'হ্যাঁ, পাঠান',
    );
    _asking = false;
    if (yes && !isClosed) await _send(amount, target.id);
  }

  Future<void> _send(num amount, int bankId) async {
    sending.value = true;
    final before = {for (final request in history.value!) request.id};
    final reply = await _repository.withdraw({
      'user_id': _userId,
      'amount': amount,
      'bank_id': bankId,
    });
    if (isClosed) return;
    await load();
    if (isClosed) return;
    sending.value = false;

    // No clear answer: the request may still be there. Asking again would hold
    // the money twice.
    final isUnclear = reply.offline || reply.status >= 500;
    final arrived =
        isUnclear &&
        history.value!.any(
          (request) =>
              !before.contains(request.id) &&
              request.amount == amount &&
              request.bankId == bankId,
        );
    if (reply.ok || arrived) {
      amountField.clear();
      showLeadSnack(
        'উইথড্র রিকোয়েস্ট পাঠানো হয়েছে। ${taka(amount)} সংরক্ষিত রাখা হয়েছে।',
      );
      unawaited(root.loadBalance());
    } else {
      problem.value = isUnclear && loadProblem.isNotEmpty
          ? 'সার্ভারের উত্তর আসেনি, তাই রিকোয়েস্টটি জমা হয়েছে কি না জানা '
                'যায়নি। আবার পাঠানোর আগে পেজটি রিফ্রেশ করে নিচের ইতিহাস দেখুন।'
          : reply.problem('উইথড্র রিকোয়েস্ট ব্যর্থ হয়েছে।');
    }
  }
}
