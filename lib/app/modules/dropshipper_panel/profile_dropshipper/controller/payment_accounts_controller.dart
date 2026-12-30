import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../../services/auth_service.dart';
import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../../root/controller/root_dropshipper_controller.dart';
import '../model/bd_phone.dart';
import '../model/payment_account.dart';
import '../repository/profile_dropshipper_repository.dart';

/// The bank and mobile wallet accounts that withdrawals are paid to.
class PaymentAccountsController extends GetxController {
  PaymentAccountsController(this._repository, this.root);

  final ProfileDropshipperRepository _repository;
  final RootDropshipperController root;

  final accounts = <PaymentAccount>[].obs;
  final methods = <PaymentMethod>[].obs;
  final loading = true.obs;
  final failed = false.obs;

  final methodId = RxnInt();
  final bankName = TextEditingController();
  final holder = TextEditingController();
  final number = TextEditingController();
  final branch = TextEditingController();
  final route = TextEditingController();

  /// The account being changed, null for a new one.
  final editingId = RxnInt();
  final saving = false.obs;
  final error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    unawaited(load());
  }

  @override
  void onClose() {
    for (final field in _fields) {
      field.dispose();
    }
    super.onClose();
  }

  List<TextEditingController> get _fields => [
    bankName,
    holder,
    number,
    branch,
    route,
  ];

  PaymentMethod? get method =>
      methods.firstWhereOrNull((m) => m.id == methodId.value);

  /// Null while loading or when loading failed.
  bool? get hasAccount =>
      loading.value || failed.value ? null : accounts.isNotEmpty;

  Future<void> load() async {
    final userId = Get.find<AuthService>().currentUser.value.id;
    if (userId == null) return;
    final (saved, available) = await (
      _repository.paymentAccounts(userId),
      _repository.paymentMethods(),
    ).wait;
    if (isClosed) return;
    failed.value = !saved.ok || !available.ok;
    if (saved.ok) {
      accounts.value = [
        for (final row in asRows(saved.data))
          if (PaymentAccount.fromJson(row) case final item when item.isActive)
            item,
      ];
    }
    if (available.ok) {
      methods.value = [
        for (final row in asRows(available.data))
          if (PaymentMethod.fromJson(row) case final item when item.isActive)
            item,
      ];
    }
    loading.value = false;
  }

  void startNew() {
    editingId.value = null;
    methodId.value = null;
    error.value = '';
    for (final field in _fields) {
      field.clear();
    }
  }

  void startEdit(PaymentAccount account) {
    editingId.value = account.id;
    methodId.value = account.methodId;
    error.value = '';
    bankName.text = account.isBank ? account.bankName : '';
    holder.text = account.holder;
    number.text = account.number;
    branch.text = account.branch;
    route.text = account.route;
  }

  String? _problem(PaymentMethod? method) {
    if (method == null) return 'পেমেন্ট মেথড নির্বাচন করুন।';
    if (!method.isBank) {
      return isBdPhone(cleanBdPhone(number.text))
          ? null
          : 'সঠিক ১১ ডিজিটের ${method.name} নম্বর দিন (যেমন: 017XXXXXXXX)।';
    }
    if (bankName.text.trim().isEmpty) return 'ব্যাংকের নাম দিন।';
    if (holder.text.trim().isEmpty) {
      return 'অ্যাকাউন্টের নাম (অ্যাকাউন্ট হোল্ডারের নাম) দিন।';
    }
    return RegExp(r'^[0-9\- ]{6,30}$').hasMatch(number.text.trim())
        ? null
        : 'সঠিক ব্যাংক অ্যাকাউন্ট নম্বর দিন (শুধু সংখ্যা)।';
  }

  /// True when saved. False leaves the reason in [error].
  Future<bool> save() async {
    if (saving.value) return false;
    final chosen = method;
    error.value = _problem(chosen) ?? '';
    if (error.isNotEmpty || chosen == null) return false;

    final id = editingId.value;
    saving.value = true;
    final reply = await _repository.savePaymentAccount({
      'payment_method_id': chosen.id,
      'account_no': chosen.isBank
          ? number.text.trim()
          : cleanBdPhone(number.text),
      'acc_name': holder.text.trim(),
      if (chosen.isBank) ...{
        'bank_name': bankName.text.trim(),
        'branch': branch.text.trim(),
        'route': route.text.trim(),
      },
    }, id: id);
    if (isClosed) return false;
    saving.value = false;
    if (!reply.ok) {
      error.value = reply.problem('সেভ করা যায়নি');
      return false;
    }
    root.tracker.track(
      id == null ? 'payment_account.add' : 'payment_account.edit',
      value: chosen.isBank ? bankName.text.trim() : chosen.name,
    );
    showLeadSnack(
      reply.message.isNotEmpty ? reply.message : 'অ্যাকাউন্ট সেভ হয়েছে',
    );
    unawaited(load());
    return true;
  }

  Future<void> remove(PaymentAccount account) async {
    final reply = await _repository.removePaymentAccount(account.id);
    if (isClosed) return;
    if (!reply.ok) {
      showLeadSnack(reply.problem('মুছে ফেলা যায়নি'), error: true);
      return;
    }
    root.tracker.track('payment_account.delete', value: account.title);
    showLeadSnack(
      reply.message.isNotEmpty ? reply.message : 'মুছে ফেলা হয়েছে',
    );
    await load();
  }
}
