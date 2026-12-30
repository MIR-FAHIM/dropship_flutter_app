import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../services/auth_service.dart';
import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/bangla.dart';
import '../../common/paged_rows.dart';
import '../../products_dropshipper/service/product_files.dart';
import '../model/feed_post.dart';
import '../repository/content_repository.dart';

/// Facebook Content: ready posts to copy, save and share.
class ContentController extends GetxController {
  ContentController(this._repository, this.root, this._files);

  final ContentRepository _repository;
  final RootDropshipperController root;
  final ProductFiles _files;

  final searchField = TextEditingController();
  final search = ''.obs;

  /// Posts whose whole text is shown.
  final opened = <int>{}.obs;

  /// The post whose photos are being saved, or 0.
  final saving = 0.obs;
  final _reacting = <int>{};

  late final posts = PagedRows<FeedPost>(
    fetch: (page) =>
        _repository.posts(page: page, search: search.value, userId: userId),
    page: (reply) => reply.dataMap,
    parse: FeedPost.fromJson,
    idOf: (post) => post.id,
    failed: 'কনটেন্ট আনা যায়নি।',
  );

  int get userId => Get.find<AuthService>().currentUser.value.id ?? 0;

  @override
  void onInit() {
    super.onInit();
    unawaited(posts.load());
  }

  @override
  void onClose() {
    searchField.dispose();
    posts.dispose();
    super.onClose();
  }

  void submitSearch(String text) {
    final wanted = text.trim();
    if (wanted == search.value) return;
    if (wanted.isNotEmpty) {
      root.tracker.track('content.search', value: wanted);
    }
    search.value = wanted;
    unawaited(posts.load());
  }

  void clearSearch() {
    searchField.clear();
    submitSearch('');
  }

  void toggleText(FeedPost post) =>
      opened.remove(post.id) ? null : opened.add(post.id);

  void openProduct(FeedPost post) =>
      root.open(DropshipperPaths.product(post.productId!));

  /// Shown at once; put back when the server says no.
  Future<void> react(FeedPost post, Reaction chosen) async {
    if (!_reacting.add(post.id)) return;
    final before = post.reaction.value;
    final count = post.likes.value;
    if (before == chosen) {
      post.reaction.value = null;
      post.likes.value = count > 0 ? count - 1 : 0;
    } else {
      post.reaction.value = chosen;
      if (before == null) post.likes.value = count + 1;
    }
    final reply = await _repository.react(post.id, chosen.name, userId);
    _reacting.remove(post.id);
    if (isClosed) return;
    if (reply.ok) {
      post.reaction.value = Reaction.of(reply.dataMap['user_reaction']);
      post.likes.value = asNumber(reply.dataMap['reactions_count']).toInt();
      return;
    }
    post.reaction.value = before;
    post.likes.value = count;
    showLeadSnack(reply.problem('Reaction failed'), error: true);
  }

  Future<void> copyText(FeedPost post) async {
    await Clipboard.setData(ClipboardData(text: post.text));
    showLeadSnack('পোস্টের টেক্সট কপি করা হয়েছে!');
  }

  Future<void> savePhotos(FeedPost post, [List<String>? only]) async {
    if (saving.value != 0) return;
    saving.value = post.id;
    final result = await _files.save(only ?? post.photos);
    if (isClosed) return;
    saving.value = 0;
    switch (result) {
      case SaveResult.saved:
        showLeadSnack('ছবি গ্যালারিতে সেভ হয়েছে।');
      case SaveResult.noPermission:
        showLeadSnack(
          'গ্যালারিতে সেভ করতে ফোনের সেটিংস থেকে অনুমতি দিন।',
          warning: true,
        );
      case SaveResult.failed:
        showLeadSnack('সেভ করা যায়নি। আবার চেষ্টা করুন।', error: true);
    }
  }
}
