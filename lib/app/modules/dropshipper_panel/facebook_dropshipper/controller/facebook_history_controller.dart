import 'dart:async';

import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../../common/site_links.dart';
import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/bangla.dart';
import '../../common/paged_rows.dart';
import '../model/fb_post.dart';
import '../repository/facebook_repository.dart';
import 'facebook_pages_controller.dart';

/// Every post made from ResellerBrain, with its likes, comments and shares.
class FacebookHistoryController extends GetxController {
  FacebookHistoryController(this._repository, this.root);

  final FacebookRepository _repository;
  final RootDropshipperController root;

  final status = ''.obs;

  /// all, published, scheduled, failed → how many
  final counts = <String, dynamic>{}.obs;

  /// likes, comments, shares of all posts
  final totals = <String, dynamic>{}.obs;
  final refreshing = false.obs;

  /// The post that is being cancelled, or 0.
  final busy = 0.obs;
  bool _refreshed = false;

  late final posts = PagedRows<FbPost>(
    fetch: (page) async {
      final reply = await _repository.posts(page, status.value);
      if (!isClosed && reply.ok) {
        counts.value = asMap(reply.dataMap['counts']);
        totals.value = asMap(reply.dataMap['totals']);
      }
      return reply;
    },
    page: (reply) => {
      'data': reply.dataMap['posts'],
      'last_page': reply.dataMap['last_page'],
    },
    parse: FbPost.fromJson,
    idOf: (post) => post.id,
    failed: 'পোস্ট হিস্টোরি আনা যায়নি।',
  );

  @override
  void onInit() {
    super.onInit();
    ever(root.path, _opened);
    _opened(root.path.value);
  }

  @override
  void onClose() {
    posts.dispose();
    super.onClose();
  }

  void _opened(String path) {
    if (FacebookPagesController.owns(path) &&
        FacebookPagesController.isHistory(path)) {
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    await posts.load(quiet: true, toTop: false);
    if (isClosed || _refreshed) return;
    // Fresh numbers once, when there is something to count.
    if (asNumber(counts['published']) + asNumber(counts['scheduled']) > 0) {
      _refreshed = true;
      await refreshStats(quiet: true);
    }
  }

  void choose(String chosen) {
    if (chosen == status.value) return;
    status.value = chosen;
    unawaited(posts.load());
  }

  Future<void> refreshStats({bool quiet = false}) async {
    if (refreshing.value) return;
    refreshing.value = true;
    final reply = await _repository.refreshStats();
    if (isClosed) return;
    refreshing.value = false;
    if (reply.ok) {
      if (!quiet) {
        final updated = banglaDigits(reply.dataMap['updated']);
        showLeadSnack('$updatedটি পোস্টের হিসাব আপডেট হয়েছে');
      }
      await posts.load(quiet: true, toTop: false);
    } else if (!quiet) {
      showLeadSnack(
        reply.problem('এখন Facebook থেকে হিসাব আনা যাচ্ছে না'),
        error: true,
      );
    }
  }

  Future<void> cancel(FbPost post) async {
    if (busy.value != 0) return;
    busy.value = post.id;
    final reply = await _repository.cancelPost(post.id);
    if (isClosed) return;
    busy.value = 0;
    if (reply.ok) {
      showLeadSnack('শিডিউল করা পোস্ট বাতিল হয়েছে');
    } else {
      showLeadSnack(
        reply.status == 409
            ? 'আগে পেজটি আবার কানেক্ট করুন, তারপর বাতিল করুন।'
            : reply.problem('বাতিল করা যায়নি'),
        error: true,
      );
    }
    // Also after a problem: it may be on the page by now.
    await posts.load(quiet: true, toTop: false);
  }

  void openProduct(int id) => root.open(DropshipperPaths.product(id));

  static Future<void> openPost(FbPost post) async {
    final uri = Uri.tryParse(post.url);
    if (uri != null && uri.isScheme('https')) await SiteLinks.open(uri);
  }
}
