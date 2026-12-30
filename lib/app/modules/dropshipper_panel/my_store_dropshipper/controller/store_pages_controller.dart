import 'dart:async';

import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../common/site_links.dart';
import '../../../../services/auth_service.dart';
import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../common/paged_rows.dart';
import '../model/store_page.dart';
import '../repository/my_store_repository.dart';
import 'my_store_controller.dart';

/// The dropshipper's landing pages.
class StorePagesController extends GetxController {
  StorePagesController(this._repository, this.root);

  final MyStoreRepository _repository;
  final RootDropshipperController root;

  /// The page that is being changed or deleted, or 0.
  final busy = 0.obs;

  int get _userId => Get.find<AuthService>().currentUser.value.id ?? 0;

  late final pages = PagedRows<StorePage>(
    fetch: (page) => _repository.pages(_userId, page),
    page: (reply) => reply.dataMap,
    parse: StorePage.fromJson,
    idOf: (page) => page.id,
    failed: 'Failed to load product pages.',
  );

  @override
  void onInit() {
    super.onInit();
    ever(root.path, _opened);
    _opened(root.path.value);
  }

  @override
  void onClose() {
    pages.dispose();
    super.onClose();
  }

  void _opened(String path) {
    if (MyStoreController.owns(path) &&
        MyStoreController.tabIn(path) == StoreTab.pages) {
      unawaited(pages.load(quiet: true, toTop: false));
    }
  }

  static Future<void> view(StorePage page) =>
      SiteLinks.open(Uri.parse(page.link));

  static Future<void> copyLink(StorePage page) async {
    await Clipboard.setData(ClipboardData(text: page.link));
    showLeadSnack('Public link copied');
  }

  Future<void> toggle(StorePage page) async {
    if (busy.value != 0) return;
    busy.value = page.id;
    final next = page.published ? 'draft' : 'published';
    final reply = await _repository.updatePage(page.id, {
      ...page.toForm(_userId),
      'published_status': next,
    });
    if (isClosed) return;
    busy.value = 0;
    if (!reply.ok) {
      showLeadSnack(reply.problem('Failed to update page status'), error: true);
      return;
    }
    _replace(StorePage.fromJson({...page.json, 'published_status': next}));
    showLeadSnack(
      next == 'published'
          ? 'Product page published (Live)'
          : 'Product page saved as Draft',
    );
  }

  /// Shows the new version of a page in the list.
  void changed(StorePage page) {
    if (pages.items.any((row) => row.id == page.id)) _replace(page);
  }

  void _replace(StorePage page) => pages.items.value = [
    for (final row in pages.items) row.id == page.id ? page : row,
  ];

  Future<void> remove(StorePage page) async {
    if (busy.value != 0) return;
    busy.value = page.id;
    final reply = await _repository.removePage(page.id);
    if (isClosed) return;
    busy.value = 0;
    // 404: it was deleted before.
    if (reply.ok || reply.status == 404) {
      pages.items.removeWhere((row) => row.id == page.id);
      showLeadSnack('Product page deleted');
    } else {
      showLeadSnack(reply.problem('Product page delete failed'), error: true);
    }
  }
}
