import 'dart:async';

import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/bangla.dart';
import '../../common/page_poller.dart';
import '../../common/paged_rows.dart';
import '../model/hire.dart';
import '../repository/experts_repository.dart';

/// The requests to experts and the jobs from them.
class MyHiresController extends GetxController {
  MyHiresController(this._repository, this.root);

  final ExpertsRepository _repository;
  final RootDropshipperController root;

  static const filters = {'all': 'সব', 'open': 'চলমান', 'completed': 'সম্পন্ন'};

  final status = 'all'.obs;
  final openCount = 0.obs;

  late final hires = PagedRows<Hire>(
    fetch: (page) async {
      final reply = await _repository.hires(status: status.value, page: page);
      if (reply.ok && !isClosed) {
        openCount.value = asNumber(
          asMap(reply.dataMap['counts'])['open'],
        ).toInt();
      }
      return reply;
    },
    page: (reply) => asMap(reply.dataMap['hires']),
    parse: Hire.fromJson,
    idOf: (hire) => hire.id,
    failed: 'লোড করা যায়নি।',
  );
  late final PagePoller _poller;

  @override
  void onInit() {
    super.onInit();
    ever(root.path, _opened);
    _opened(root.path.value);
    _poller = PagePoller(root.path, _isHere, hires.refreshTop);
  }

  @override
  void onClose() {
    _poller.dispose();
    hires.dispose();
    super.onClose();
  }

  static bool _isHere(String path) => path == DropshipperPaths.myHires;

  void _opened(String path) {
    if (_isHere(path)) unawaited(hires.load(quiet: true));
  }

  void choose(String chosen) {
    if (status.value == chosen) return;
    status.value = chosen;
    unawaited(hires.load());
  }

  void open(Hire hire) => root.open(DropshipperPaths.hire(hire.id));
}
