import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/bangla.dart';
import '../repository/partnership_repository.dart';

/// Joining a marketer with a code, who may then see how the orders go.
class PartnershipController extends GetxController {
  PartnershipController(this._repository, this.root);

  final PartnershipRepository _repository;
  final RootDropshipperController root;

  final loading = true.obs;
  final problem = ''.obs;

  /// The marketer of now; empty when there is none.
  final partnership = <String, dynamic>{}.obs;

  final codeField = TextEditingController();
  final codeError = ''.obs;
  final checking = false.obs;

  /// Whose code it is; empty until it was checked.
  final found = <String, dynamic>{}.obs;

  /// The code that was checked. The field may be changed after that.
  String _code = '';
  final consent = false.obs;
  final busy = false.obs;

  /// The code of a link that was checked by itself already.
  String _fromLink = '';

  @override
  void onInit() {
    super.onInit();
    ever(root.path, _opened);
    _opened(root.path.value);
  }

  @override
  void onClose() {
    codeField.dispose();
    super.onClose();
  }

  void _opened(String path) {
    if (path.split('?').first == DropshipperPaths.partnership) {
      unawaited(load());
    }
  }

  Future<void> load() async {
    problem.value = '';
    final reply = await _repository.relationship();
    if (isClosed) return;
    loading.value = false;
    if (!reply.ok) {
      problem.value = reply.problem('তথ্য আনা যায়নি।');
      return;
    }
    partnership.value = reply.dataMap;
    if (partnership.isEmpty) _checkLink();
  }

  /// Opened from a marketer's link: the code is checked right away.
  void _checkLink() {
    final code = (Uri.tryParse(root.path.value)?.queryParameters['ref'] ?? '')
        .trim();
    if (code.isEmpty || code == _fromLink) return;
    _fromLink = code;
    codeField.text = code;
    unawaited(_check(code));
  }

  void typed(String _) {
    codeError.value = '';
    // Another code is another marketer: look again before joining.
    found.clear();
    consent.value = false;
  }

  Future<void> check() async {
    final code = codeField.text.trim();
    if (code.isEmpty) {
      codeError.value = 'কোডটি লিখুন।';
      return;
    }
    root.tracker.track('partnership.preview');
    await _check(code);
  }

  Future<void> _check(String code) async {
    if (checking.value) return;
    checking.value = true;
    codeError.value = '';
    found.clear();
    consent.value = false;
    final reply = await _repository.preview(code);
    if (isClosed) return;
    checking.value = false;
    if (codeField.text.trim() != code) return; // Changed while it was checked.
    if (reply.ok) {
      _code = code;
      found.value = reply.dataMap;
      return;
    }
    codeError.value = switch (reply.status) {
      404 => 'কোডটি বৈধ নয় বা মেয়াদ শেষ হয়ে গেছে।',
      409 => 'আপনি ইতিমধ্যে একজন মার্কেটারের সাথে সংযুক্ত।',
      // The server's reason is about the 48 signs of an invitation.
      422 => 'কোডটি ঠিক নেই। আবার দেখে লিখুন।',
      _ => reply.problem('কোড যাচাই করতে সমস্যা হয়েছে।'),
    };
  }

  Future<void> accept() async {
    if (busy.value || !consent.value || found.isEmpty) return;
    busy.value = true;
    final reply = await _repository.accept(
      _code,
      '${found['consent_version'] ?? 'pilot-v1'}',
    );
    if (isClosed) return;
    busy.value = false;
    if (reply.ok) {
      root.tracker.track('partnership.accept');
      codeField.clear();
      found.clear();
      consent.value = false;
      showLeadSnack('মার্কেটার পার্টনারশিপ সফলভাবে গ্রহণ করা হয়েছে');
    } else {
      showLeadSnack(reply.problem('গ্রহণ করতে সমস্যা হয়েছে।'), error: true);
    }
    // Also after a problem: only the answer may have got lost.
    await load();
  }

  Future<void> end() async {
    if (busy.value) return;
    busy.value = true;
    final reply = await _repository.end(asNumber(partnership['id']).toInt());
    if (isClosed) return;
    busy.value = false;
    if (reply.ok) {
      root.tracker.track('partnership.end');
      showLeadSnack('পার্টনারশিপ শেষ করা হয়েছে');
    } else {
      showLeadSnack(
        reply.problem('সম্পর্ক শেষ করতে সমস্যা হয়েছে।'),
        error: true,
      );
    }
    await load();
  }
}
