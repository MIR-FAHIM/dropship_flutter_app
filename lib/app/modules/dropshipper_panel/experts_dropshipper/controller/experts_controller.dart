import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../model/ad_expert.dart';
import '../repository/experts_repository.dart';

/// Hire Experts: people who run ads, and services with a fixed description.
class ExpertsController extends GetxController {
  ExpertsController(this._repository, this.root);

  final ExpertsRepository _repository;
  final RootDropshipperController root;

  final services = <ExpertService>[].obs;
  final allExperts = <AdExpert>[].obs;
  final loading = true.obs;
  final problem = ''.obs;

  /// Empty for all.
  final skill = ''.obs;
  final platform = ''.obs;
  final searchField = TextEditingController();
  final search = ''.obs;
  Timer? _typing;

  /// A late answer to an old search is dropped.
  int _request = 0;

  bool get wantsAds => skill.isEmpty || skill.value == 'ad_marketer';

  /// The server does not search these.
  List<AdExpert> get experts => [
    if (wantsAds)
      for (final expert in allExperts)
        if ((platform.isEmpty || expert.platforms.contains(platform.value)) &&
            expert.name.toLowerCase().contains(search.value.toLowerCase()))
          expert,
  ];

  @override
  void onInit() {
    super.onInit();
    ever(root.path, _opened);
    _opened(root.path.value);
  }

  @override
  void onClose() {
    _typing?.cancel();
    searchField.dispose();
    super.onClose();
  }

  void _opened(String path) {
    if (path == DropshipperPaths.hireExperts) unawaited(load());
  }

  /// Rows on screen stay until the new ones are here.
  Future<void> load() =>
      Future.wait([_loadServices(quiet: true), _loadExperts()]);

  Future<void> _loadServices({bool quiet = false}) async {
    final request = ++_request;
    if (!quiet || services.isEmpty) loading.value = true;
    final reply = await _repository.services(
      skill: skill.value,
      search: search.value,
    );
    if (isClosed || request != _request) return;
    loading.value = false;
    problem.value = reply.ok ? '' : reply.problem('লোড করা যায়নি।');
    services.value = asRows(
      reply.dataMap['services'],
    ).map(ExpertService.fromJson).toList();
  }

  Future<void> _loadExperts() async {
    final reply = await _repository.experts();
    if (isClosed || !reply.ok) return;
    allExperts.value = asRows(
      reply.dataMap['experts'],
    ).map(AdExpert.fromJson).toList();
  }

  void chooseSkill(String chosen) {
    if (skill.value == chosen) return;
    skill.value = chosen;
    unawaited(_loadServices());
  }

  void typed(String text) {
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 400), () {
      if (search.value == text.trim()) return;
      search.value = text.trim();
      unawaited(_loadServices());
    });
  }

  /// The ad expert behind a service. Their own form has the price and the
  /// wallet lock, so it is used for the service too.
  AdExpert? expertOf(ExpertService service) =>
      allExperts.firstWhereOrNull((expert) => expert.id == service.expertId);

  int? sentFor(ExpertService service) {
    final expert = expertOf(service);
    return service.openRequest ?? expert?.openRequest;
  }

  /// [id] 0: the list, when the request is not known.
  void openRequest(int id) =>
      root.open(id == 0 ? DropshipperPaths.myHires : DropshipperPaths.hire(id));
}
