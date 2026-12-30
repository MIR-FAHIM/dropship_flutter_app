import 'dart:async';

import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/bangla.dart';
import '../../common/page_poller.dart';
import '../../common/paged_rows.dart';
import '../model/sourcing_request.dart';
import '../repository/sourcing_repository.dart';

/// The requests that were sent, with our team's answers.
class SourcingController extends GetxController {
  SourcingController(this._repository, this.root);

  final SourcingRepository _repository;
  final RootDropshipperController root;

  final status = 'all'.obs;
  final counts = <String, dynamic>{}.obs;

  /// The request that is being withdrawn, or 0.
  final withdrawing = 0.obs;

  late final requests = PagedRows<SourcingRequest>(
    fetch: (page) async {
      final reply = await _repository.requests(
        status: status.value,
        page: page,
      );
      if (reply.ok && !isClosed) counts.value = asMap(reply.dataMap['counts']);
      return reply;
    },
    page: (reply) => asMap(reply.dataMap['requests']),
    parse: SourcingRequest.fromJson,
    idOf: (request) => request.id,
    failed: 'রিকোয়েস্ট লোড করা যায়নি',
  );
  late final PagePoller _poller;

  /// [en] or [bn], as chosen at the top of the app.
  String t(String en, String bn) => root.inBangla.value ? bn : en;

  String name(TwoNames? names, [String other = '']) =>
      names == null ? other : t(names.$1, names.$2);

  int count(String key) => asNumber(counts[key]).toInt();

  @override
  void onInit() {
    super.onInit();
    ever(root.path, _opened);
    _opened(root.path.value);
    // A confirmed price shows up by itself.
    _poller = PagePoller(root.path, _isHere, requests.refreshTop);
  }

  @override
  void onClose() {
    _poller.dispose();
    requests.dispose();
    super.onClose();
  }

  static bool _isHere(String path) =>
      path.split('?').first == DropshipperPaths.sourcing;

  void _opened(String path) {
    if (_isHere(path)) unawaited(load());
  }

  Future<void> load() => requests.load(quiet: true);

  void choose(String chosen) {
    if (status.value == chosen) return;
    status.value = chosen;
    unawaited(requests.load(toTop: false));
  }

  Future<void> withdraw(SourcingRequest request) async {
    if (withdrawing.value != 0) return;
    withdrawing.value = request.id;
    final reply = await _repository.withdraw(request.id);
    if (isClosed) return;
    withdrawing.value = 0;
    if (reply.ok) {
      showLeadSnack(
        t('Request withdrawn.', 'রিকোয়েস্ট প্রত্যাহার করা হয়েছে।'),
      );
    } else {
      showLeadSnack(
        reply.problem(t('Could not withdraw.', 'প্রত্যাহার করা যায়নি।')),
        error: true,
      );
    }
    // Also after a problem: our team may have answered in the meantime.
    unawaited(requests.load(quiet: true, toTop: false));
  }
}
