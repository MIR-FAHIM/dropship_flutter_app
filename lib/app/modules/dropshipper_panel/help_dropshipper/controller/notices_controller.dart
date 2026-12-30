import 'dart:async';

import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/bangla.dart';
import '../../common/paged_rows.dart';
import '../repository/help_dropshipper_repository.dart';

/// Notice Board. The homepage shows the first three.
class NoticesController extends GetxController {
  NoticesController(this._repository, this.root);

  final HelpDropshipperRepository _repository;
  final RootDropshipperController root;

  late final notices = PagedRows<Map<String, dynamic>>(
    fetch: _repository.notices,
    page: (reply) =>
        reply.data is List ? {'data': reply.data} : asMap(reply.data),
    parse: (row) => row,
    idOf: (row) => asNumber(row['id']).toInt(),
    failed: 'Failed to load notices',
  );

  @override
  void onInit() {
    super.onInit();
    ever(root.path, _opened);
    _opened(root.path.value);
  }

  @override
  void onClose() {
    notices.dispose();
    super.onClose();
  }

  void _opened(String path) {
    if (path == DropshipperPaths.notices) unawaited(notices.load(quiet: true));
  }
}
