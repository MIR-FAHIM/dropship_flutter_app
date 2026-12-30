import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../common/bangla.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../controller/product_details_controller.dart';
import '../model/product.dart';
import 'widgets/photo_viewer.dart';
import 'widgets/product_parts.dart';

/// Reports once that [child] was really scrolled onto the screen.
class ProductSeen extends StatefulWidget {
  const ProductSeen(this.name, {super.key, required this.child});

  /// Section name in the activity report.
  final String name;
  final Widget child;

  @override
  State<ProductSeen> createState() => _ProductSeenState();
}

class _ProductSeenState extends State<ProductSeen> {
  ScrollPosition? _position;
  bool _seen = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _position?.removeListener(_check);
    _position = Scrollable.of(context).position..addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    super.dispose();
  }

  void _check() {
    if (_seen || !mounted) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    // About 100 px of it above the bars at the bottom.
    if (top > MediaQuery.sizeOf(context).height - 240) return;
    _seen = true;
    final controller = Get.find<ProductDetailsController>();
    controller.root.tracker.track(
      'product.section_seen',
      subjectId: controller.id.value,
      value: widget.name,
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// How to sell it, step by step. Closed until asked for.
class ProductGuide extends StatelessWidget {
  const ProductGuide(this.product, {super.key});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final steps = [
      'ডেসক্রিপশন পড়ে প্রোডাক্ট সম্পর্কে বিস্তারিত জেনে নিন।',
      'বিজ্ঞাপনের জন্য সঠিক কনটেন্ট ও কপি "সোশ্যাল কনটেন্ট" থেকে নিন।',
      'কাস্টমারের সাধারণ প্রশ্নের সঠিক উত্তর "প্রশ্নোত্তর" থেকে দিন।',
      'ছবি ও কনটেন্ট ডাউনলোড করে নিজের বিক্রয়মূল্য ঠিক করে আপনার পেজ বা '
          'প্ল্যাটফর্মে পোস্ট করুন।',
      'চাইলে নিজের প্রাইস ও ব্র্যান্ডিং দিয়ে ল্যান্ডিং পেজ বানিয়ে '
          'কাস্টমারের সাথে শেয়ার করুন।',
      'অর্ডার পেলে SKU (${product.sku.isEmpty ? 'N/A' : product.sku}) দিয়ে '
          'পণ্যটি খুঁজে আপনার প্রাইসে অর্ডার প্লেস করুন।',
      'রিটার্ন এড়াতে অর্ডার প্লেস করার আগে অবশ্যই কাস্টমারকে রি-কনফার্ম করুন '
          'এবং ফ্রড চেক সম্পন্ন করুন।',
    ];
    return HomeCard(
      padding: EdgeInsets.zero,
      child: ProductFold(
        title: '📌 রিসেলারদের জন্য করণীয় নির্দেশিকা',
        child: Column(
          children: [
            for (final (index, step) in steps.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 26,
                      child: Text(
                        '${banglaDigits(index + 1)}.',
                        style: TextStyle(
                          color: AppColors.primaryColor,
                          fontSize: 13,
                          height: 1.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Expanded(
                      child: HomeText(
                        step,
                        color: index == steps.length - 1
                            ? AppColors.redTextColor
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A title that opens and closes what is below it.
class ProductFold extends StatelessWidget {
  const ProductFold({
    super.key,
    required this.title,
    required this.child,
    this.onOpened,
  });

  final String title;
  final Widget child;
  final VoidCallback? onOpened;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: ExpansionTile(
      shape: const Border(),
      collapsedShape: const Border(),
      iconColor: AppColors.primaryColor,
      collapsedIconColor: AppColors.homeTextColor3,
      tilePadding: const EdgeInsets.symmetric(horizontal: 14),
      childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
      onExpansionChanged: (open) => open ? onOpened?.call() : null,
      title: Text(
        title,
        style: TextStyle(
          color: AppColors.homeTextColor1,
          fontSize: 14,
          height: 1.4,
          fontWeight: FontWeight.w700,
        ),
      ),
      children: [child],
    ),
  );
}

class ProductVideos extends GetView<ProductDetailsController> {
  const ProductVideos(this.product, {super.key});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final videos = product.videos;
    return HomeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HomeCardTitle('🎬 প্রোডাক্ট ভিডিও (${banglaDigits(videos.length)})'),
          for (final video in videos) _video(video),
        ],
      ),
    );
  }

  Widget _video(ProductVideo video) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          button: true,
          label: 'Play video',
          child: InkWell(
            onTap: () => controller.playVideo(video),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 112,
                height: 74,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ProductPhoto(video.poster, width: 112),
                    const ColoredBox(
                      color: Color(0x66000000),
                      child: Icon(
                        Icons.play_circle_fill_rounded,
                        color: Colors.white,
                        size: 34,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeText(
                [
                  if (video.isPrimary) 'প্রধান ভিডিও',
                  video.source,
                  if (video.variant.isNotEmpty) video.variant,
                ].join(' · '),
                size: 12,
                color: AppColors.homeTextColor3,
              ),
              if (video.title.isNotEmpty) HomeText(video.title),
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                children: [
                  HomeSmallButton(
                    'লিংক কপি',
                    onTap: () => controller.copyVideoLink(video),
                  ),
                  if (video.isFile)
                    HomeSmallButton(
                      'সেভ করুন',
                      onTap: () => controller.saveVideo(video),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class ProductDescription extends GetView<ProductDetailsController> {
  const ProductDescription(this.product, {super.key});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final text = product.description;
    return HomeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HomeCardTitle(
            'পণ্যের বিবরণ',
            trailing: text.isEmpty
                ? null
                : HomeSmallButton('কপি', onTap: controller.copyDescription),
          ),
          SelectableText(
            text.isEmpty ? 'কোনো বিবরণ দেওয়া হয়নি।' : text,
            style: TextStyle(
              color: AppColors.homeTextColor2,
              fontSize: 13.5,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

/// Photos to save, ready captions, and answers for customers.
class ProductTabs extends GetView<ProductDetailsController> {
  const ProductTabs(this.product, {super.key});

  final Product product;

  @override
  Widget build(BuildContext context) => HomeCard(
    child: Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 6,
              children: [
                for (final tab in ProductTab.values)
                  ProductChip(
                    tab.label,
                    selected: controller.tab.value == tab,
                    onTap: () => controller.openTab(tab),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          switch (controller.tab.value) {
            ProductTab.images => _Images(product),
            ProductTab.social => const _Captions(),
            ProductTab.questions => const _Questions(),
          },
        ],
      ),
    ),
  );
}

class _Images extends GetView<ProductDetailsController> {
  const _Images(this.product);

  final Product product;

  @override
  Widget build(BuildContext context) {
    final photos = product.images;
    if (photos.isEmpty) return const HomeText('কোনো গ্যালারি ছবি নেই।');
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 130,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: photos.length,
      itemBuilder: (_, index) => ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(
              onTap: () => showProductPhotos(
                context,
                photos,
                index,
                onSave: (url) => controller.savePhotos([url]),
              ),
              child: ProductPhoto(photos[index], width: 130),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: IconButton(
                tooltip: 'Save photo',
                visualDensity: VisualDensity.compact,
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xCC0B111C),
                ),
                onPressed: () => controller.savePhotos([photos[index]]),
                icon: const Icon(
                  Icons.download_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Captions extends GetView<ProductDetailsController> {
  const _Captions();

  static const _platforms = {
    'all': 'All',
    'facebook': 'Facebook',
    'instagram': 'Instagram',
    'tiktok': 'TikTok',
    'whatsapp': 'WhatsApp',
    'general': 'General',
  };

  @override
  Widget build(BuildContext context) => Obx(() {
    final all = controller.captions.value;
    if (controller.captionsFailed.value) {
      return ProductMessage(
        'কনটেন্ট আনা যায়নি।',
        onRetry: controller.loadCaptions,
      );
    }
    if (all == null) return const HomeLoadingRows(count: 2, height: 90);
    if (all.isEmpty) {
      return const HomeText(
        'এই পণ্যের জন্য এখনো কোনো ক্যাপশন যোগ করা হয়নি। যোগ হলে এখানে পাবেন।',
      );
    }
    final platform = controller.platform.value;
    final shown = [
      for (final item in all)
        if (platform == 'all' || item.platform == platform) item,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            spacing: 6,
            children: [
              for (final MapEntry(:key, :value) in _platforms.entries)
                if (key == 'all' || all.any((item) => item.platform == key))
                  ProductChip(
                    value,
                    selected: platform == key,
                    onTap: () => controller.choosePlatform(key),
                  ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        for (final item in shown)
          _TextBox(
            title: item.title,
            note: _platforms[item.platform] ?? item.platform,
            text: plainText(item.html),
            buttons: [
              HomeSmallButton(
                'ক্যাপশন কপি',
                onTap: () => controller.copyCaption(item),
              ),
            ],
          ),
      ],
    );
  });
}

class _TextBox extends StatelessWidget {
  const _TextBox({
    required this.title,
    required this.note,
    required this.text,
    required this.buttons,
  });

  final String title;
  final String note;
  final String text;
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFF0B111C),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: AppColors.homeTextColor1,
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        HomeText(note, size: 11.5, color: AppColors.accentBlue),
        const SizedBox(height: 4),
        HomeText(text),
        const SizedBox(height: 6),
        Wrap(spacing: 6, children: buttons),
      ],
    ),
  );
}

class _Questions extends StatefulWidget {
  const _Questions();

  @override
  State<_Questions> createState() => _QuestionsState();
}

class _QuestionsState extends State<_Questions> {
  final controller = Get.find<ProductDetailsController>();
  String _search = '';

  @override
  Widget build(BuildContext context) => Obx(() {
    final all = controller.questions.value;
    if (controller.questionsFailed.value) {
      return ProductMessage(
        'প্রশ্নোত্তর আনা যায়নি।',
        onRetry: controller.loadQuestions,
      );
    }
    if (all == null) return const HomeLoadingRows(count: 3);
    if (all.isEmpty) {
      return const HomeText(
        'এই প্রোডাক্টের জন্য এখনো কোনো প্রশ্নোত্তর যুক্ত করা হয়নি।',
      );
    }
    final term = _search.trim().toLowerCase();
    final shown = [
      for (final item in all)
        if ('${item.question} ${plainText(item.html)}'.toLowerCase().contains(
          term,
        ))
          item,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          onChanged: (text) => setState(() => _search = text),
          style: authInputStyle,
          decoration: authDecoration(
            hint: 'প্রশ্ন বা উত্তর খুঁজুন',
            icon: Icons.search_rounded,
          ),
        ),
        const SizedBox(height: 8),
        if (shown.isEmpty)
          HomeText('"$_search" দিয়ে কোনো প্রশ্নোত্তর পাওয়া যায়নি'),
        for (final item in shown)
          Container(
            key: ValueKey(item.id),
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF0B111C),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ProductFold(
              title: item.question,
              onOpened: () => controller.questionOpened(item),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HomeText(plainText(item.html)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    children: [
                      HomeSmallButton(
                        'উত্তর কপি',
                        onTap: () => controller.copyAnswer(item),
                      ),
                      HomeSmallButton(
                        'প্রশ্ন + উত্তর কপি',
                        onTap: () =>
                            controller.copyAnswer(item, withQuestion: true),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  });
}
