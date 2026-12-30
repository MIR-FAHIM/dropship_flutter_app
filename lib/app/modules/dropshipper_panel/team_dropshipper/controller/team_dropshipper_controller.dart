import 'dart:async';

import 'package:get/get.dart';

import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/paged_rows.dart';
import '../model/seller_team.dart';
import '../repository/team_dropshipper_repository.dart';

/// My Team: the seller code, progress to verified, and the sellers per level.
class TeamDropshipperController extends GetxController {
  TeamDropshipperController(this._repository, this.root);

  final TeamDropshipperRepository _repository;
  final RootDropshipperController root;

  /// Null until it was loaded once.
  final team = Rxn<SellerTeam>();
  final loading = true.obs;
  final failed = false.obs;

  final level = 1.obs;
  late final members = PagedRows<TeamMember>(
    fetch: (page) => _repository.members(level: level.value, page: page),
    page: (reply) => {...reply.dataMap, 'data': reply.dataMap['members']},
    parse: TeamMember.fromJson,
    idOf: (member) => member.id,
    failed: 'টিমের তথ্য আনা যায়নি। কিছুক্ষণ পর আবার চেষ্টা করুন।',
  );

  @override
  void onInit() {
    super.onInit();
    ever(root.path, _opened);
    _opened(root.path.value);
  }

  @override
  void onClose() {
    members.dispose();
    super.onClose();
  }

  void _opened(String path) {
    if (path == DropshipperPaths.myTeam) unawaited(load());
  }

  Future<void> load() => Future.wait([_loadTeam(), members.load(quiet: true)]);

  Future<void> _loadTeam() async {
    final reply = await _repository.summary();
    if (isClosed) return;
    loading.value = false;
    failed.value = !reply.ok;
    if (reply.ok) team.value = SellerTeam.fromJson(reply.dataMap);
  }

  void chooseLevel(int chosen) {
    if (level.value == chosen) return;
    level.value = chosen;
    unawaited(members.load(toTop: false));
  }
}
