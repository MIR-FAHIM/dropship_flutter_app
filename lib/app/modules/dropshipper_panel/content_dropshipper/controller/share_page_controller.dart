import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../../services/auth_service.dart';
import '../../../root/controller/root_dropshipper_controller.dart';
import '../model/feed_post.dart';
import '../repository/content_repository.dart';

/// Puts a ready post on one of the dropshipper's own Facebook pages.
class SharePageController extends GetxController {
  SharePageController(this._repository, this.root);

  final ContentRepository _repository;
  final RootDropshipperController root;

  /// Null until they were loaded.
  final pages = Rxn<List<FeedPage>>();
  final pageId = RxnInt();
  final caption = TextEditingController();
  final sending = false.obs;
  final problem = ''.obs;

  @override
  void onClose() {
    caption.dispose();
    super.onClose();
  }

  void start(FeedPost post) {
    caption.text = post.text;
    problem.value = '';
    pages.value = null;
    pageId.value = null;
    unawaited(load());
  }

  Future<void> load() async {
    problem.value = '';
    final reply = await _repository.pages(
      Get.find<AuthService>().currentUser.value.id ?? 0,
    );
    if (isClosed) return;
    if (!reply.ok) {
      problem.value = reply.problem('আপনার পেজগুলো আনা যায়নি।');
      return;
    }
    final found = asRows(reply.data).map(FeedPage.fromJson).toList();
    pages.value = found;
    if (found.length == 1) pageId.value = found.single.id;
  }

  /// True when it is on the page.
  Future<bool> publish(FeedPost post) async {
    final page = pageId.value;
    if (sending.value) return false;
    if (page == null) {
      problem.value = 'অনুগ্রহ করে আপনার ফেসবুক পেজ সিলেক্ট করুন';
      return false;
    }
    problem.value = '';
    sending.value = true;
    final reply = await _repository.shareToPage(
      post.id,
      page,
      caption.text.trim(),
    );
    if (isClosed) return false;
    sending.value = false;
    if (reply.offline) {
      // It may be on the page already: posting again would make two.
      problem.value =
          'উত্তর পাওয়া যায়নি। আবার পাঠানোর আগে আপনার ফেসবুক পেজে দেখুন পোস্টটি '
          'হয়ে গেছে কিনা।';
    } else if (!reply.ok) {
      problem.value = reply.problem('ফেসবুক পেজে পোস্ট করতে ব্যর্থ হয়েছে');
    }
    return reply.ok;
  }
}
