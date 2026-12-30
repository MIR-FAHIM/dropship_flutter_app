import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../products_dropshipper/model/product.dart' show taka;
import '../../products_dropshipper/view/widgets/photo_viewer.dart';
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/content_controller.dart';
import '../model/feed_post.dart';
import 'comments_sheet.dart';
import 'share_page_sheet.dart';

class FeedPostCard extends GetView<ContentController> {
  const FeedPostCard(this.post, {super.key});

  final FeedPost post;

  static const _short = 220;

  @override
  Widget build(BuildContext context) => HomeCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(),
        if (post.productId != null) _product(),
        const SizedBox(height: 10),
        if (post.title.isNotEmpty) HomeCardTitle(post.title),
        Obx(_text),
        if (post.photos.isNotEmpty) ...[
          const SizedBox(height: 10),
          _Photos(post.photos, onOpen: (index) => _openPhoto(context, index)),
        ],
        Obx(() => _counts(context)),
        const Divider(color: Color(0xFF1E293B), height: 12),
        _actions(context),
      ],
    ),
  );

  void _openPhoto(BuildContext context, int index) => showProductPhotos(
    context,
    post.photos,
    index,
    onSave: (url) => controller.savePhotos(post, [url]),
  );

  Widget _header() => Row(
    spacing: 10,
    children: [
      const CircleAvatar(
        radius: 19,
        backgroundColor: Color(0xFF1877F2),
        child: Icon(Icons.facebook_rounded, color: Colors.white),
      ),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              post.author,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.homeTextColor1,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            HomeText(
              timeAgo(post.created),
              size: 11.5,
              color: AppColors.homeTextColor3,
            ),
          ],
        ),
      ),
    ],
  );

  Widget _product() => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Material(
      color: const Color(0xFF0B111C),
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => controller.openProduct(post),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            spacing: 10,
            children: [
              Icon(
                Icons.shopping_bag_outlined,
                size: 19,
                color: AppColors.primaryColor,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.productName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.homeTextColor1,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    HomeText(
                      [
                        if (post.productSku.isNotEmpty)
                          'SKU: ${post.productSku}',
                        if (post.productPrice > 0) taka(post.productPrice),
                      ].join(' · '),
                      size: 12,
                      color: AppColors.homeTextColor3,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: AppColors.homeTextColor3,
                semanticLabel: 'View Product',
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _text() {
    final long = post.text.characters.length > _short;
    final whole = controller.opened.contains(post.id);
    final shown = long && !whole
        ? '${post.text.characters.take(_short)}...'
        : post.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(children: _withHashtags(shown)),
          style: TextStyle(
            color: AppColors.homeTextColor2,
            fontSize: 13.5,
            height: 1.55,
            fontWeight: FontWeight.w400,
          ),
        ),
        if (long)
          HomeSmallButton(
            whole ? 'See less' : 'See more',
            onTap: () => controller.toggleText(post),
          ),
      ],
    );
  }

  static List<TextSpan> _withHashtags(String text) {
    final spans = <TextSpan>[];
    text.splitMapJoin(
      RegExp(r'#[\w\u0980-\u09FF]+'),
      onMatch: (match) {
        spans.add(
          TextSpan(
            text: match[0],
            style: TextStyle(color: AppColors.accentBlue),
          ),
        );
        return '';
      },
      onNonMatch: (part) {
        spans.add(TextSpan(text: part));
        return '';
      },
    );
    return spans;
  }

  Widget _counts(BuildContext context) {
    final likes = post.likes.value;
    final comments = post.comments.value;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Expanded(
            child: HomeText(
              likes > 0 ? '👍❤️🤗 $likes' : 'Be the first to react',
              size: 12,
              color: AppColors.homeTextColor3,
            ),
          ),
          if (comments > 0)
            TextButton(
              onPressed: () => showCommentsSheet(context, post),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.homeTextColor3,
                visualDensity: VisualDensity.compact,
                textStyle: const TextStyle(fontSize: 12),
              ),
              child: Text(
                '$comments ${comments == 1 ? 'comment' : 'comments'}',
              ),
            )
          else
            const SizedBox(height: 32),
          if (post.shares > 0)
            HomeText(
              '${post.shares} shares',
              size: 12,
              color: AppColors.homeTextColor3,
            ),
        ],
      ),
    );
  }

  Widget _actions(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    children: [
      _ReactButton(post),
      _Action(
        Icons.mode_comment_outlined,
        'Comment',
        () => showCommentsSheet(context, post),
      ),
      _Action(
        Icons.copy_rounded,
        'Copy',
        post.text.isEmpty ? null : () => controller.copyText(post),
      ),
      if (post.photos.isNotEmpty)
        Obx(
          () => _Action(
            Icons.download_rounded,
            controller.saving.value == post.id ? 'Saving…' : 'Images',
            controller.saving.value == 0
                ? () => controller.savePhotos(post)
                : null,
          ),
        ),
      _Action(
        Icons.share_outlined,
        'Share',
        () => showSharePageSheet(context, post),
      ),
    ],
  );
}

class _Action extends StatelessWidget {
  const _Action(this.icon, this.label, this.onTap);

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: onTap,
    style: TextButton.styleFrom(
      foregroundColor: AppColors.homeTextColor2,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
    ),
    icon: Icon(icon, size: 17),
    label: Text(label),
  );
}

/// A tap likes, or takes the reaction away. The arrow shows all of them.
class _ReactButton extends GetView<ContentController> {
  const _ReactButton(this.post);

  final FeedPost post;

  @override
  Widget build(BuildContext context) => Obx(() {
    final mine = post.reaction.value;
    return MenuAnchor(
      style: const MenuStyle(
        backgroundColor: WidgetStatePropertyAll(Color(0xFF1A2333)),
      ),
      menuChildren: [
        // Two rows, so it fits next to the edge of a small phone.
        SizedBox(
          width: 208,
          child: Wrap(
            children: [
              for (final reaction in Reaction.values)
                Builder(
                  builder: (context) => TextButton(
                    onPressed: () {
                      MenuController.maybeOf(context)?.close();
                      controller.react(post, reaction);
                    },
                    style: TextButton.styleFrom(
                      minimumSize: const Size(52, 48),
                      padding: EdgeInsets.zero,
                      alignment: Alignment.center,
                      backgroundColor: reaction == mine
                          ? const Color(0xFF134E4A)
                          : null,
                    ),
                    child: Semantics(
                      label: reaction.label,
                      excludeSemantics: true,
                      child: Text(
                        reaction.emoji,
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
      builder: (_, menu, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextButton(
            onPressed: () => controller.react(post, mine ?? Reaction.like),
            onLongPress: menu.open,
            style: TextButton.styleFrom(
              foregroundColor: mine == null
                  ? AppColors.homeTextColor2
                  : AppColors.primaryColor,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(48, 40),
              textStyle: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: Text(
              mine == null ? '👍 Like' : '${mine.emoji} ${mine.label}',
            ),
          ),
          IconButton(
            tooltip: 'Other reactions',
            visualDensity: VisualDensity.compact,
            onPressed: () => menu.isOpen ? menu.close() : menu.open(),
            icon: Icon(
              Icons.add_reaction_outlined,
              size: 17,
              color: AppColors.homeTextColor3,
            ),
          ),
        ],
      ),
    );
  });
}

/// Up to five photos, the last one with how many more there are.
class _Photos extends StatelessWidget {
  const _Photos(this.photos, {required this.onOpen});

  final List<String> photos;
  final void Function(int index) onOpen;

  @override
  Widget build(BuildContext context) {
    final shown = photos.length > 5 ? 5 : photos.length;
    if (shown == 1) return AspectRatio(aspectRatio: 1, child: _photo(0, 1));
    final rows = switch (shown) {
      2 => [(0, 2)],
      3 => [(0, 1), (1, 3)],
      4 => [(0, 2), (2, 4)],
      _ => [(0, 2), (2, 5)],
    };
    return Column(
      spacing: 4,
      children: [
        for (final (from, to) in rows)
          AspectRatio(
            // One wide photo, or squares side by side.
            aspectRatio: to - from == 1 ? 1.6 : (to - from).toDouble(),
            child: Row(
              spacing: 4,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = from; i < to; i++)
                  Expanded(child: _photo(i, shown)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _photo(int index, int shown) {
    final more = index == shown - 1 ? photos.length - shown : 0;
    return Semantics(
      button: true,
      label: 'Photo ${index + 1}',
      child: GestureDetector(
        onTap: () => onOpen(index),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ProductPhoto(photos[index], width: shown == 1 ? 400 : 200),
              if (more > 0)
                ColoredBox(
                  color: Colors.black54,
                  child: Center(
                    child: Text(
                      '+$more',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
