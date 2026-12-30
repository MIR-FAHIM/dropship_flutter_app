import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../../common/site_links.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/bangla.dart';
import '../../common/full_screen_form.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/facebook_post_controller.dart';
import '../model/fb_page.dart';
import 'fb_parts.dart';

Future<void> openFacebookPost(BuildContext context, int product) {
  Get.find<FacebookPostController>().start(product);
  return Navigator.of(context).push<void>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => const FacebookPostView(),
    ),
  );
}

class FacebookPostView extends GetView<FacebookPostController> {
  const FacebookPostView({super.key});

  void _toPages(BuildContext context) {
    Navigator.pop(context);
    controller.root.open(DropshipperPaths.facebookPages);
  }

  @override
  Widget build(BuildContext context) => Obx(() {
    final results = controller.results.value;
    final pages = controller.pages.toList();
    final chosen = controller.chosenPages.length;
    final later = controller.later.value;
    final posting = controller.posting.value;
    final problem = controller.problem.value;
    final loading = controller.loading.value;
    return FullScreenForm(
      title: 'Facebook-এ পোস্ট করুন',
      button: loading || problem.isNotEmpty
          ? const SizedBox.shrink()
          : pages.isEmpty
          ? FbButton(
              'Facebook পেজ কানেক্ট করুন',
              onTap: () => _toPages(context),
            )
          : results != null
          ? Row(
              spacing: 10,
              children: [
                Expanded(
                  child: AuthOutlineButton(
                    label: 'আরেকটি পোস্ট',
                    onTap: controller.another,
                  ),
                ),
                Expanded(
                  child: FbButton(
                    'শেষ',
                    icon: Icons.check_rounded,
                    onTap: () => Navigator.pop(context),
                  ),
                ),
              ],
            )
          : FbButton(
              posting
                  ? 'পোস্ট হচ্ছে…'
                  : later
                  ? 'পোস্ট শিডিউল করুন'
                  : chosen > 1
                  ? '${banglaDigits(chosen)}টি পেজে পোস্ট করুন'
                  : 'এখনই পোস্ট করুন',
              icon: later ? Icons.schedule_send_rounded : Icons.send_rounded,
              loading: posting,
              onTap: chosen == 0 ? null : controller.publish,
            ),
      children: loading
          ? const [HomeLoadingRows(count: 5, height: 70)]
          : problem.isNotEmpty
          ? [ProductMessage(problem, onRetry: controller.load)]
          : pages.isEmpty
          ? const [
              ProductMessage(
                'আপনার কোনো Facebook পেজ কানেক্ট করা নেই। আগে পেজ কানেক্ট করুন — '
                'মাত্র ১ মিনিট লাগবে।',
              ),
            ]
          : results != null
          ? [for (final result in results) _result(context, result)]
          : [
              _card('১. কোন পেজে পোস্ট করবেন', _pages),
              _card('২. আপনার বিক্রয় মূল্য ও ক্যাপশন', _text),
              _photos(),
              _card('৪. কখন পোস্ট হবে', () => _when(context)),
              const HomeCardTitle('প্রিভিউ — পেজে এমন দেখাবে'),
              const _Preview(),
            ],
    );
  });

  Widget _card(String title, List<Widget> Function() children) => HomeCard(
    child: Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [HomeCardTitle(title), ...children()],
      ),
    ),
  );

  List<Widget> _pages() => [
    Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final page in controller.pages)
          ProductChip(
            '${controller.chosenPages.contains(page.id) ? '✓ ' : ''}'
            '${page.name}${page.connected ? '' : ' · আবার কানেক্ট দরকার'}',
            selected: controller.chosenPages.contains(page.id),
            onTap: page.connected ? () => controller.togglePage(page) : null,
          ),
      ],
    ),
  ];

  List<Widget> _text() => [
    AuthField(
      label: 'আপনার বিক্রয় মূল্য (৳)',
      controller: controller.priceField,
      keyboardType: TextInputType.number,
      onChanged: controller.priceTyped,
    ),
    AuthField(
      label: 'ক্যাপশন',
      controller: controller.captionField,
      maxLines: 9,
      maxLength: FacebookPostController.maxCaption,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      textCapitalization: TextCapitalization.sentences,
      onChanged: (_) => controller.edited.value = true,
    ),
    if (controller.edited.value)
      Align(
        alignment: Alignment.centerLeft,
        child: HomeSmallButton('নতুন করে লিখুন', onTap: controller.writeAgain),
      ),
  ];

  Widget _photos() => HomeCard(
    child: Obx(() {
      final images = controller.images.toList();
      final chosen = controller.chosenPhotos.toList();
      final most = images.length < controller.maxPhotos
          ? images.length
          : controller.maxPhotos;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeCardTitle(
            '৩. ছবি (${banglaDigits(chosen.length)}/${banglaDigits(most)})',
          ),
          HomeText(
            images.isEmpty
                ? 'এই প্রোডাক্টের কোনো ছবি নেই — শুধু লেখা পোস্ট হবে।'
                : 'একটি পোস্টে সব ছবি যাবে।',
            size: 12.5,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (index, url) in images.indexed)
                _photo(index, url, chosen.indexOf(index) + 1),
            ],
          ),
        ],
      );
    }),
  );

  /// [place] in the post, 0 when it is not in it.
  Widget _photo(int index, String url, int place) => Semantics(
    button: true,
    selected: place > 0,
    label: 'ছবি ${banglaDigits(index + 1)}',
    child: InkWell(
      onTap: () => controller.togglePhoto(index),
      child: Opacity(
        opacity: place > 0 ? 1 : 0.55,
        child: Container(
          width: 66,
          height: 66,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              width: 2,
              color: place > 0 ? fbBlue : Colors.transparent,
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ProductPhoto(url, width: 66),
              if (place > 0)
                Align(
                  alignment: Alignment.topRight,
                  child: CircleAvatar(
                    radius: 10,
                    backgroundColor: fbBlue,
                    child: Text(
                      banglaDigits(place),
                      style: const TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );

  List<Widget> _when(BuildContext context) => [
    Wrap(
      spacing: 8,
      children: [
        ProductChip(
          'এখনই',
          selected: !controller.later.value,
          onTap: () => controller.later.value = false,
        ),
        ProductChip(
          'সময় ঠিক করুন',
          selected: controller.later.value,
          onTap: () => controller.later.value = true,
        ),
      ],
    ),
    if (controller.later.value) ...[
      const SizedBox(height: 8),
      AuthOutlineButton(
        label: banglaDateTime(controller.time.value.toIso8601String()),
        icon: Icons.event_rounded,
        onTap: () => _chooseTime(context),
      ),
    ],
  ];

  Future<void> _chooseTime(BuildContext context) async {
    final now = controller.time.value;
    final first = DateUtils.dateOnly(controller.firstTime);
    final day = await showDatePicker(
      context: context,
      initialDate: now.isBefore(first) ? first : now,
      firstDate: first,
      lastDate: controller.lastTime,
    );
    if (day == null || !context.mounted) return;
    final hour = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
    );
    if (hour == null) return;
    controller.time.value = DateTime(
      day.year,
      day.month,
      day.day,
      hour.hour,
      hour.minute,
    );
  }

  Widget _result(BuildContext context, PostResult result) => HomeCard(
    accent: result.ok ? AppColors.greenTextColor : AppColors.redTextColor,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeCardTitle(result.page),
        HomeText(
          result.ok
              ? result.scheduled
                    ? 'নির্ধারিত সময়ে পোস্ট হবে ✓'
                    : 'পোস্ট হয়েছে ✓'
              : result.reconnect
              ? 'পেজটি আবার কানেক্ট করতে হবে।'
              : 'Facebook পোস্টটি নেয়নি: ${result.message}',
        ),
        if (result.ok && !result.scheduled && result.url.startsWith('https://'))
          HomeSmallButton(
            'Facebook-এ দেখুন',
            onTap: () => SiteLinks.open(Uri.parse(result.url)),
          ),
        if (!result.ok && result.reconnect)
          HomeSmallButton('এখানে কানেক্ট করুন', onTap: () => _toPages(context)),
      ],
    ),
  );
}

/// The post as Facebook shows it.
class _Preview extends GetView<FacebookPostController> {
  const _Preview();

  @override
  Widget build(BuildContext context) => Obx(() {
    final pages = controller.pages.toList();
    final chosen = controller.chosenPages.toSet();
    final FbPage page = pages.firstWhere(
      (page) => chosen.contains(page.id),
      orElse: () => pages.first,
    );
    final photos = [
      for (final index in controller.chosenPhotos) controller.images[index],
    ];
    const dark = TextStyle(color: Color(0xFF111827), fontSize: 13, height: 1.4);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              spacing: 10,
              children: [
                FbAvatar(page.picture, page.name, size: 36),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        page.name,
                        style: dark.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        'এখন · 🌎',
                        style: dark.copyWith(
                          fontSize: 11,
                          color: const Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: ListenableBuilder(
              listenable: controller.captionField,
              builder: (_, _) => Text(
                controller.captionField.text.isEmpty
                    ? '…'
                    : controller.captionField.text,
                maxLines: 9,
                overflow: TextOverflow.ellipsis,
                style: dark,
              ),
            ),
          ),
          if (photos.length == 1)
            AspectRatio(aspectRatio: 1.2, child: ProductPhoto(photos.single)),
          if (photos.length > 1)
            for (var row = 0; row < photos.length && row < 4; row += 2)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: SizedBox(
                  height: 120,
                  child: Row(
                    spacing: 2,
                    children: [
                      for (var i = row; i < row + 2 && i < photos.length; i++)
                        Expanded(
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              ProductPhoto(photos[i]),
                              if (i == 3 && photos.length > 4)
                                ColoredBox(
                                  color: Colors.black54,
                                  child: Center(
                                    child: Text(
                                      '+${photos.length - 4}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          const Padding(
            padding: EdgeInsets.all(10),
            child: Wrap(
              alignment: WrapAlignment.spaceAround,
              spacing: 8,
              children: [
                Text('👍 Like', style: dark),
                Text('💬 Comment', style: dark),
                Text('↗ Share', style: dark),
              ],
            ),
          ),
        ],
      ),
    );
  });
}
