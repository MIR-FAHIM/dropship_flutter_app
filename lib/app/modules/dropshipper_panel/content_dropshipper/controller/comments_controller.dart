import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../../services/auth_service.dart';
import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../model/feed_post.dart';
import '../repository/content_repository.dart';

/// The comments of the post that is open.
class CommentsController extends GetxController {
  CommentsController(this._repository);

  final ContentRepository _repository;

  /// Null until they were loaded.
  final comments = Rxn<List<FeedComment>>();
  final problem = ''.obs;

  /// The comment that is being answered, or null for a new one.
  final replyTo = Rxn<FeedComment>();
  final field = TextEditingController();
  final focus = FocusNode();
  final sending = false.obs;

  FeedPost? _post;

  int get _userId => Get.find<AuthService>().currentUser.value.id ?? 0;

  bool canDelete(FeedComment comment) => comment.userId == _userId;

  @override
  void onClose() {
    field.dispose();
    focus.dispose();
    super.onClose();
  }

  void start(FeedPost post) {
    if (_post != post) field.clear();
    _post = post;
    comments.value = null;
    replyTo.value = null;
    unawaited(load());
  }

  Future<void> load() async {
    final post = _post;
    if (post == null) return;
    problem.value = '';
    final reply = await _repository.comments(post.id);
    if (isClosed || _post != post) return;
    if (!reply.ok) {
      problem.value = reply.problem('মন্তব্য আনা যায়নি।');
      return;
    }
    final rows = asRows(reply.data).map(FeedComment.fromJson).toList();
    comments.value = rows;
    post.comments.value = rows.fold(
      rows.length,
      (count, comment) => count + comment.replies.length,
    );
  }

  void answer(FeedComment? comment) {
    replyTo.value = comment;
    if (comment != null) focus.requestFocus();
  }

  Future<void> send() async {
    final post = _post;
    final text = field.text.trim();
    if (post == null || text.isEmpty || sending.value) return;
    sending.value = true;
    final to = replyTo.value;
    final reply = await _repository.addComment(
      post.id,
      text,
      _userId,
      to: to?.id,
    );
    if (isClosed) return;
    sending.value = false;
    if (!reply.ok) {
      showLeadSnack(
        reply.problem('মন্তব্য প্রকাশে ব্যর্থ হয়েছে'),
        error: true,
      );
      unawaited(load()); // It may be there: the answer can get lost.
      return;
    }
    field.clear();
    replyTo.value = null;
    unawaited(load());
  }

  Future<void> delete(FeedComment comment) async {
    final reply = await _repository.deleteComment(comment.id);
    if (isClosed) return;
    if (!reply.ok) {
      showLeadSnack(reply.problem('মুছে ফেলতে ব্যর্থ হয়েছে'), error: true);
    }
    unawaited(load());
  }
}
