import 'dart:async';

import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../../common/site_links.dart';
import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/on_return.dart';
import '../model/fb_page.dart';
import '../repository/facebook_repository.dart';

/// Facebook Pages: connect a page, see if it still works, take it away. The
/// login is on Facebook. After it the pages are chosen here, or on our website
/// when the phone does not send that address to the app; the list loads again.
class FacebookPagesController extends GetxController {
  FacebookPagesController(this._repository, this.root);

  final FacebookRepository _repository;
  final RootDropshipperController root;

  final loading = true.obs;
  final problem = ''.obs;
  final pages = <FbPage>[].obs;

  /// False: our server has no Facebook app yet.
  final configured = true.obs;
  final starting = false.obs;

  /// The page that is being checked or taken away, or 0.
  final busy = 0.obs;

  /// The second tab
  final history = false.obs;

  late final OnReturn _return;

  /// They went to Facebook and may come back with new pages.
  bool _connecting = false;

  static bool owns(String path) =>
      path.split('?').first == DropshipperPaths.facebookPages;

  static bool isHistory(String path) =>
      Uri.tryParse(path)?.queryParameters['tab'] == 'history';

  @override
  void onInit() {
    super.onInit();
    ever(root.path, _opened);
    _return = OnReturn(root.path, owns, load);
    _opened(root.path.value);
  }

  @override
  void onClose() {
    _return.dispose();
    super.onClose();
  }

  void _opened(String path) {
    if (!owns(path)) return;
    final wasHistory = history.value;
    history.value = isHistory(path);
    // Changing the tab needs no new list.
    if (loading.value || wasHistory == history.value) unawaited(load());
  }

  void openTab({required bool toHistory}) {
    if (toHistory == history.value) return;
    root.path.value = toHistory
        ? '${DropshipperPaths.facebookPages}?tab=history'
        : DropshipperPaths.facebookPages;
  }

  List<FbPage> get broken => [
    for (final page in pages)
      if (!page.connected) page,
  ];

  Future<void> load() async {
    final before = {
      for (final page in pages)
        if (page.connected) page.id,
    };
    final reply = await _repository.pages();
    if (isClosed) return;
    loading.value = false;
    if (!reply.ok) {
      if (pages.isEmpty) {
        problem.value = reply.problem('পেজের তালিকা আনা যায়নি।');
      }
      return;
    }
    problem.value = '';
    configured.value = reply.dataMap['configured'] != false;
    pages.value = asRows(reply.dataMap['pages']).map(FbPage.fromJson).toList();
    if (!_connecting) return;
    _connecting = false;
    if (pages.any((page) => page.connected && !before.contains(page.id))) {
      showLeadSnack('পেজ কানেক্ট হয়েছে');
    }
  }

  /// [again]: the page that stopped working.
  Future<void> connect({FbPage? again}) async {
    if (starting.value) return;
    if (again == null) {
      root.tracker.track('fbpage.connect_start');
    } else {
      root.tracker.track('fbpage.reconnect', value: again.name);
    }
    starting.value = true;
    final reply = await _repository.startConnect();
    if (isClosed) return;
    starting.value = false;
    final url = Uri.tryParse('${reply.dataMap['url'] ?? ''}');
    if (!reply.ok || url == null || !url.isScheme('https')) {
      showLeadSnack(reply.problem('এখন কানেক্ট করা যাচ্ছে না'), error: true);
      return;
    }
    _connecting = true;
    await SiteLinks.openOver(url);
  }

  Future<void> check(FbPage page) async {
    if (busy.value != 0) return;
    root.tracker.track('fbpage.check', value: page.name);
    busy.value = page.id;
    final reply = await _repository.check(page.id);
    if (isClosed) return;
    busy.value = 0;
    if (!reply.ok) {
      showLeadSnack(reply.problem('চেক করা যায়নি'), error: true);
      return;
    }
    if (reply.dataMap['status'] == 'connected') {
      showLeadSnack('কানেকশন ঠিক আছে ✓');
    } else {
      showLeadSnack('পেজটি আবার কানেক্ট করতে হবে', warning: true);
    }
    await load();
  }

  Future<void> disconnect(FbPage page) async {
    if (busy.value != 0) return;
    busy.value = page.id;
    final reply = await _repository.disconnect(page.id);
    if (isClosed) return;
    busy.value = 0;
    if (reply.ok || reply.status == 404) {
      root.tracker.track('fbpage.disconnect', value: page.name);
      pages.removeWhere((row) => row.id == page.id);
      showLeadSnack('পেজ ডিসকানেক্ট হয়েছে');
    } else {
      showLeadSnack(reply.problem('ডিসকানেক্ট করা যায়নি'), error: true);
    }
  }
}
