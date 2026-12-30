import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../common/ask_first.dart';
import '../../common/panel_sheet.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../orders_dropshipper/view/widgets/order_bits.dart' show OrderTag;
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/comments_controller.dart';
import '../model/feed_post.dart';

Future<void> showCommentsSheet(BuildContext context, FeedPost post) {
  Get.find<CommentsController>().start(post);
  return showPanelSheet<void>(context, const _CommentsSheet());
}

class _CommentsSheet extends GetView<CommentsController> {
  const _CommentsSheet();

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const HomeCardTitle('Comments'),
      Flexible(child: Obx(_list)),
      const SizedBox(height: 8),
      Obx(_replyNote),
      _box(),
    ],
  );

  Widget _list() {
    final comments = controller.comments.value;
    if (comments == null) {
      return controller.problem.isEmpty
          ? const HomeLoadingRows()
          : ProductMessage(controller.problem.value, onRetry: controller.load);
    }
    if (comments.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: HomeText('এখনও কোনো মন্তব্য নেই। প্রথম মন্তব্যটি আপনিই করুন!'),
      );
    }
    return ListView(
      shrinkWrap: true,
      children: [
        for (final comment in comments) ...[
          _Comment(comment, onReply: () => controller.answer(comment)),
          for (final reply in comment.replies)
            Padding(
              padding: const EdgeInsets.only(left: 36),
              child: _Comment(reply),
            ),
        ],
      ],
    );
  }

  Widget _replyNote() {
    final to = controller.replyTo.value;
    if (to == null) return const SizedBox.shrink();
    return Row(
      children: [
        Expanded(
          child: HomeText(
            'Reply to ${to.author}',
            size: 12,
            color: AppColors.primaryColor,
          ),
        ),
        IconButton(
          tooltip: 'Cancel reply',
          visualDensity: VisualDensity.compact,
          onPressed: () => controller.answer(null),
          icon: Icon(
            Icons.close_rounded,
            size: 17,
            color: AppColors.homeTextColor3,
          ),
        ),
      ],
    );
  }

  Widget _box() => TextField(
    controller: controller.field,
    focusNode: controller.focus,
    minLines: 1,
    maxLines: 4,
    maxLength: 2000,
    textCapitalization: TextCapitalization.sentences,
    style: authInputStyle,
    decoration: authDecoration(
      hint: 'Write a comment...',
      suffix: Obx(
        () => IconButton(
          tooltip: 'Post Comment',
          onPressed: controller.sending.value ? null : controller.send,
          icon: Icon(
            Icons.send_rounded,
            size: 19,
            color: controller.sending.value
                ? AppColors.homeTextColor3
                : AppColors.primaryColor,
          ),
        ),
      ),
    ),
  );
}

class _Comment extends GetView<CommentsController> {
  const _Comment(this.comment, {this.onReply});

  final FeedComment comment;

  /// Null for a reply: those have no answers of their own.
  final VoidCallback? onReply;

  Future<void> _delete() async {
    final yes = await askFirst(
      'মন্তব্যটি মুছে ফেলবেন?',
      text: comment.text,
      yes: 'মুছে ফেলুন',
    );
    if (yes) await controller.delete(comment);
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF1A2333),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    comment.author,
                    style: TextStyle(
                      color: AppColors.homeTextColor1,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (comment.isAdmin)
                    OrderTag('Admin', color: AppColors.accentBlue),
                ],
              ),
              HomeText(comment.text),
            ],
          ),
        ),
        Row(
          children: [
            const SizedBox(width: 12),
            HomeText(
              timeAgo(comment.created),
              size: 11.5,
              color: AppColors.homeTextColor3,
            ),
            if (onReply != null)
              TextButton(
                onPressed: onReply,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  textStyle: const TextStyle(fontSize: 12),
                ),
                child: const Text('Reply'),
              ),
            if (controller.canDelete(comment))
              IconButton(
                tooltip: 'Delete comment',
                visualDensity: VisualDensity.compact,
                onPressed: _delete,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 17,
                  color: AppColors.homeTextColor3,
                ),
              ),
          ],
        ),
      ],
    ),
  );
}
