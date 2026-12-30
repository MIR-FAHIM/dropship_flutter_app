import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../../services/session_service.dart';
import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../../app_update/service/app_update_service.dart';
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../common/bangla.dart';
import '../model/bd_phone.dart';
import '../model/profile_step.dart';
import '../repository/profile_dropshipper_repository.dart';
import 'payment_accounts_controller.dart';

/// Profile overview, and its Info and Contact forms.
class ProfileDropshipperController extends GetxController {
  ProfileDropshipperController(
    this._repository,
    this.root,
    this.payments,
    this._session,
  );

  final ProfileDropshipperRepository _repository;
  final RootDropshipperController root;
  final PaymentAccountsController payments;
  final SessionService _session;

  /// Empty until loaded.
  final profile = <String, dynamic>{}.obs;
  final loading = true.obs;
  final failed = false.obs;

  /// Seller code, delivered orders and team; empty until loaded.
  final team = <String, dynamic>{}.obs;

  final saving = false.obs;
  final infoError = ''.obs;
  final contactError = ''.obs;

  final name = TextEditingController();
  final businessName = TextEditingController();
  final address = TextEditingController();
  final supportPhone = TextEditingController();
  final whatsapp = TextEditingController();
  final supportOnInvoice = false.obs;

  final checkingUpdate = false.obs;

  @override
  void onInit() {
    super.onInit();
    unawaited(load());
  }

  @override
  void onClose() {
    for (final field in [name, businessName, address, supportPhone, whatsapp]) {
      field.dispose();
    }
    super.onClose();
  }

  Future<void> load() => Future.wait([_loadProfile(), _loadTeam()]);

  @override
  Future<void> refresh() => Future.wait([
    load(),
    payments.load(),
    root.loadBalance(),
    _session.check(force: true),
  ]);

  Future<void> _loadProfile() async {
    loading.value = true;
    final reply = await _repository.profile();
    if (isClosed) return;
    loading.value = false;
    failed.value = !reply.ok;
    if (reply.ok) _show(reply.dataMap);
  }

  Future<void> _loadTeam() async {
    final reply = await _repository.sellerTeam();
    if (!isClosed && reply.ok) team.value = reply.dataMap;
  }

  void _show(Map<String, dynamic> data) {
    profile.value = data;
    resetForms();
  }

  /// Puts the saved values back in the forms.
  void resetForms() {
    String text(String key) => '${profile[key] ?? ''}';
    name.text = text('name');
    businessName.text = text('business_name');
    address.text = text('address');
    supportPhone.text = text('support_phone');
    whatsapp.text = text('whatsapp_number');
    supportOnInvoice.value = profile['show_support_on_invoice'] == true;
    infoError.value = '';
    contactError.value = '';
  }

  List<ProfileStep> get steps =>
      profileSteps(profile, hasPaymentAccount: payments.hasAccount);

  bool get isVerified =>
      const {'1', 'true'}.contains('${profile['is_verified']}');

  String get joined => shortDateTime(profile['created_at']).split(',').first;

  /* ------------------------------------------------------------- forms */

  Future<void> saveInfo() => _save(
    infoError,
    () {
      if (name.text.trim().length < 2) return 'আপনার নাম দিন।';
      if (businessName.text.trim().length < 2) return 'শপ বা পেইজ নাম দিন।';
      return null;
    },
    () => _repository.saveInfo({
      'name': name.text.trim(),
      'business_name': businessName.text.trim(),
      'address': address.text.trim(),
    }),
  );

  Future<void> saveContact() {
    final support = cleanBdPhone(supportPhone.text);
    final chat = cleanBdPhone(whatsapp.text);
    return _save(
      contactError,
      () {
        if (support.isNotEmpty && !isBdPhone(support)) {
          return 'সঠিক ১১ ডিজিটের সাপোর্ট নাম্বার দিন (যেমন: 017XXXXXXXX)।';
        }
        if (chat.isNotEmpty && !isBdPhone(chat)) {
          return 'সঠিক ১১ ডিজিটের WhatsApp নাম্বার দিন।';
        }
        if (supportOnInvoice.value && support.isEmpty) {
          return 'ইনভয়েসে দেখাতে চাইলে সাপোর্ট নাম্বার দিন।';
        }
        return null;
      },
      () => _repository.saveContact({
        'support_phone': support,
        'whatsapp_number': chat,
        'show_support_on_invoice': supportOnInvoice.value,
      }),
    );
  }

  Future<void> _save(
    RxString error,
    String? Function() problem,
    Future<ApiReply> Function() send,
  ) async {
    if (saving.value) return;
    error.value = problem() ?? '';
    if (error.isNotEmpty) return;
    saving.value = true;
    final reply = await send();
    if (isClosed) return;
    saving.value = false;
    if (!reply.ok) {
      error.value = reply.problem('সেভ করা যায়নি');
      return;
    }
    _show(reply.dataMap);
    showLeadSnack(reply.message.isEmpty ? 'সেভ হয়েছে' : reply.message);
    // The menu shows the name too.
    unawaited(_session.check(force: true));
  }

  void useLoginNumber(TextEditingController field) =>
      field.text = '${profile['phone'] ?? ''}';

  /* --------------------------------------------------------------- app */

  Future<void> checkForUpdate() async {
    if (checkingUpdate.value) return;
    checkingUpdate.value = true;
    final result = await Get.find<AppUpdateService>().checkForUpdate(
      manual: true,
    );
    if (isClosed) return;
    checkingUpdate.value = false;
    switch (result) {
      case AppUpdateCheck.available:
        break; // The update message is on the screen.
      case AppUpdateCheck.upToDate:
        showLeadSnack('আপনার অ্যাপটি আপডেট আছে');
      case AppUpdateCheck.failed:
        showLeadSnack('আপডেট দেখা যায়নি। আবার চেষ্টা করুন।', error: true);
    }
  }
}
