import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/page_poller.dart';
import '../model/hire.dart';
import '../repository/experts_repository.dart';

/// One request or job: what happens now, its money and its messages.
class HireDetailsController extends GetxController {
  HireDetailsController(this._repository, this.root);

  final ExpertsRepository _repository;
  final RootDropshipperController root;

  final hire = Rxn<Hire>();
  final problem = ''.obs;

  /// Something is being sent.
  final busy = false.obs;

  final messageField = TextEditingController();
  final linkField = TextEditingController();
  final messageFocus = FocusNode();
  final linkError = ''.obs;

  final rating = 5.obs;
  final reviewField = TextEditingController();

  int? _id;

  /// Goes up with every change, so an older answer does not undo it.
  int _request = 0;
  late final PagePoller _poller;

  @override
  void onInit() {
    super.onInit();
    ever(root.path, _opened);
    _opened(root.path.value);
    _poller = PagePoller(root.path, (path) => _idIn(path) != null, _refresh);
  }

  @override
  void onClose() {
    _poller.dispose();
    messageField.dispose();
    linkField.dispose();
    reviewField.dispose();
    messageFocus.dispose();
    super.onClose();
  }

  static int? _idIn(String path) {
    final uri = Uri.tryParse(path);
    return uri?.path == DropshipperPaths.myHires
        ? int.tryParse(uri!.queryParameters['open'] ?? '')
        : null;
  }

  void _opened(String path) {
    final id = _idIn(path);
    if (id == null) return;
    if (id != _id) {
      _id = id;
      hire.value = null;
      messageField.clear();
      linkField.clear();
      linkError.value = '';
      reviewField.clear();
      rating.value = 5;
      busy.value = false;
    }
    unawaited(load());
  }

  Future<void> load() async {
    problem.value = '';
    await _get(quiet: false);
  }

  Future<void> _refresh() => busy.value ? Future.value() : _get(quiet: true);

  Future<void> _get({required bool quiet}) async {
    final request = ++_request;
    final reply = await _repository.hire(_id!);
    if (isClosed || request != _request) return;
    if (reply.ok) {
      problem.value = '';
      hire.value = Hire.fromJson(reply.dataMap);
    } else if (hire.value == null) {
      problem.value = reply.status == 404
          ? 'এই কাজটি পাওয়া যায়নি।'
          : 'লোড করা যায়নি। একটু পরে আবার চেষ্টা করুন।';
    } else if (!quiet) {
      showLeadSnack(reply.problem('লোড করা যায়নি।'), error: true);
    }
  }

  /// True when the server did it.
  Future<bool> _run(
    String action, [
    Map<String, dynamic> body = const {},
    String done = '',
  ]) async {
    final id = _id;
    if (busy.value || id == null) return false;
    busy.value = true;
    final request = ++_request;
    final reply = await _repository.act(id, action, body);
    if (isClosed) return false;
    if (reply.ok) {
      switch (action) {
        case 'updates':
          root.tracker.track('hires.message_send', subjectId: id);
        case 'review':
          root.tracker.track(
            'hires.rate',
            subjectId: id,
            value: '${body['rating']}',
          );
        default:
          root.tracker.track(
            'hires.status_change',
            subjectId: id,
            value: action,
          );
      }
    }
    if (id != _id) return reply.ok; // Another one was opened meanwhile.
    busy.value = false;
    if (reply.ok) {
      if (request == _request) hire.value = Hire.fromJson(reply.dataMap);
      if (done.isNotEmpty) showLeadSnack(done);
      if (action == 'money' || action == 'cancel') {
        unawaited(root.loadBalance());
      }
      return true;
    }
    showLeadSnack(reply.problem('সমস্যা হয়েছে।'), error: true);
    // It may have changed, or the answer got lost on the way.
    await _get(quiet: true);
    return false;
  }

  Future<void> answerPrice(bool agree) => _run(
    'price',
    {'agree': agree},
    agree ? 'ধন্যবাদ! কাজ এগোচ্ছে।' : 'ResellerBrain অন্য এক্সপার্ট খুঁজবে।',
  );

  Future<void> agreeTotal(num total) => _run('money', {
    'total': total,
  }, 'ধন্যবাদ! টাকা আপনার ওয়ালেটে লক করা হয়েছে।');

  Future<void> complete() =>
      _run('complete', const {}, 'কাজ সম্পন্ন হিসেবে চিহ্নিত হয়েছে।');

  Future<void> cancel(String reason) => _run(
    'cancel',
    {'reason': reason},
    hire.value?.moneyInUse ?? false
        ? 'ResellerBrain অ্যাডের খরচ যাচাই করে কাজ বন্ধ করবে।'
        : 'অনুরোধ নেওয়া হয়েছে।',
  );

  Future<void> review() {
    final text = reviewField.text.trim();
    return _run('review', {
      'rating': rating.value,
      if (text.isNotEmpty) 'review': text,
    }, 'রিভিউ দেওয়ার জন্য ধন্যবাদ!');
  }

  Future<void> send() async {
    final text = messageField.text.trim();
    var link = linkField.text.trim();
    if (text.length < 2 || busy.value) return;
    if (link.isNotEmpty) {
      if (!link.contains('://')) link = 'https://$link';
      final uri = Uri.tryParse(link);
      if (uri == null || !uri.host.contains('.') || link.contains(' ')) {
        linkError.value = 'লিংকটি ঠিক নেই।';
        return;
      }
    }
    linkError.value = '';
    final id = _id;
    final last = _lastMine;
    final sent = await _run('updates', {
      'body': text,
      if (link.isNotEmpty) 'link': link,
    });
    if (isClosed || id != _id) return;
    // Also when only the answer got lost: the message is in the list then.
    final now = _lastMine;
    if (sent || (now != null && now.id != last?.id && now.text == text)) {
      messageField.clear();
      linkField.clear();
    }
  }

  HireUpdate? get _lastMine => hire.value?.updates
      .where((update) => update.isMine)
      .fold<HireUpdate?>(
        null,
        (last, update) => last == null || update.id > last.id ? update : last,
      );
}
