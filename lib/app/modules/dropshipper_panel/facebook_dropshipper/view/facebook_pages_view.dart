import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../common/ask_first.dart';
import '../../common/bangla.dart';
import '../../common/page_contents.dart';
import '../../common/panel_page.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../orders_dropshipper/view/widgets/order_bits.dart' show OrderTag;
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/facebook_choose_controller.dart';
import '../controller/facebook_pages_controller.dart';
import '../model/fb_page.dart';
import 'facebook_choose_view.dart';
import 'facebook_history_view.dart';
import 'fb_parts.dart';

class FacebookPagesView extends GetView<FacebookPagesController> {
  const FacebookPagesView({super.key});

  @override
  Widget build(BuildContext context) => Obx(
    () => _choosing
        ? const FacebookChooseView()
        : controller.history.value && controller.pages.isNotEmpty
        ? const FacebookHistoryView()
        : PanelPage(
            name: 'facebook-pages',
            onRefresh: controller.load,
            slivers: [
              const FacebookTop(),
              SliverToBoxAdapter(child: PageContents(child: Obx(_contents))),
            ],
          ),
  );

  bool get _choosing {
    final choose = Get.find<FacebookChooseController>();
    return choose.key.isNotEmpty || choose.problem.isNotEmpty;
  }

  Widget _contents() {
    final pages = controller.pages.toList();
    final starting = controller.starting.value;
    final configured = controller.configured.value;
    if (controller.loading.value) return const HomeLoadingRows(height: 90);
    if (controller.problem.isNotEmpty) {
      return ProductMessage(controller.problem.value, onRetry: controller.load);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!configured)
          const AuthBanner(
            'Facebook কানেক্ট এখনো চালু হয়নি। শিগগিরই চালু হবে।',
            tone: AuthTone.info,
          ),
        if (pages.isEmpty)
          HomeCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const HomeCardTitle('মাত্র ৩ ধাপে কানেক্ট করুন'),
                for (final (number, text) in const [
                  (
                    '১',
                    'নিচের নীল বাটনে চাপুন — Facebook-এর নিজের লগইন পেজ খুলবে।',
                  ),
                  ('২', 'লগইন করে আপনার পেজটি বাছাই করুন এবং অনুমতি দিন।'),
                  ('৩', _lastStep),
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 10,
                      children: [
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: fbBlue,
                          child: Text(
                            number,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Expanded(child: HomeText(text)),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                _connect('Facebook দিয়ে কানেক্ট করুন', starting, configured),
              ],
            ),
          )
        else ...[
          for (final page in pages) _PageCard(page, key: ValueKey(page.id)),
          _connect('আরেকটি পেজ যোগ করুন', starting, configured),
          const Padding(
            padding: EdgeInsets.fromLTRB(4, 8, 4, 14),
            child: HomeText(_lastStep, size: 12.5),
          ),
        ],
        const _Safety(),
      ],
    );
  }

  static const _lastStep =
      'এরপর আপনার পেজে টিক দিয়ে "কানেক্ট করুন" চাপুন। এটি অ্যাপে না এসে '
      'ওয়েবসাইটে খুললে সেখানেই টিক দিন, তারপর ব্রাউজার বন্ধ করে অ্যাপে ফিরে '
      'আসুন। ওয়েবসাইট লগইন চাইলে এই একই অ্যাকাউন্ট দিয়ে লগইন করুন।';

  Widget _connect(String label, bool starting, bool configured) => FbButton(
    label,
    loading: starting,
    onTap: configured ? controller.connect : null,
  );
}

/// What this page is for, a page that stopped working, and the two tabs.
class FacebookTop extends GetView<FacebookPagesController> {
  const FacebookTop({super.key});

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Obx(() {
        final broken = controller.broken;
        final count = controller.pages.length;
        final starting = controller.starting.value;
        final configured = controller.configured.value;
        final history = controller.history.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const HomeText(
              'আপনার Facebook পেজ ResellerBrain-এর সাথে কানেক্ট করুন — তারপর '
              'প্রোডাক্ট সরাসরি আপনার পেজে পোস্ট করতে পারবেন।',
            ),
            if (broken.isNotEmpty) ...[
              const SizedBox(height: 12),
              AuthBanner(
                '${broken.map((page) => page.name).join(', ')} পেজে এখন পোস্ট '
                'করা যাচ্ছে না। আবার কানেক্ট করুন — আগের পোস্ট ও সেটিং সব থাকবে।',
                tone: AuthTone.warning,
              ),
              FbButton(
                'আবার কানেক্ট করুন',
                loading: starting,
                onTap: configured
                    ? () => controller.connect(
                        again: broken.length == 1 ? broken.single : null,
                      )
                    : null,
              ),
            ],
            if (count > 0) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  ProductChip(
                    'আমার পেজ (${banglaDigits(count)})',
                    selected: !history,
                    onTap: () => controller.openTab(toHistory: false),
                  ),
                  ProductChip(
                    'পোস্ট হিস্টোরি',
                    selected: history,
                    onTap: () => controller.openTab(toHistory: true),
                  ),
                ],
              ),
            ],
          ],
        );
      }),
    ),
  );
}

class _PageCard extends GetView<FacebookPagesController> {
  const _PageCard(this.page, {super.key});

  final FbPage page;

  Future<void> _disconnect() async {
    final yes = await askFirst(
      'পেজটি ডিসকানেক্ট করবেন?',
      text: '"${page.name}" পেজে এরপর ResellerBrain থেকে পোস্ট করা যাবে না।',
      yes: 'ডিসকানেক্ট',
    );
    if (yes) await controller.disconnect(page);
  }

  @override
  Widget build(BuildContext context) => HomeCard(
    accent: page.connected ? null : AppColors.golden,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: 12,
          children: [
            FbAvatar(page.picture, page.name),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    page.name,
                    style: TextStyle(
                      color: AppColors.homeTextColor1,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (page.category.isNotEmpty)
                    HomeText(page.category, size: 12),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: page.connected
              ? OrderTag('কানেক্টেড', color: AppColors.greenTextColor)
              : OrderTag('আবার কানেক্ট দরকার', color: AppColors.golden),
        ),
        if (!page.connected) ...[
          const SizedBox(height: 8),
          const HomeText(
            'Facebook এই পেজের অনুমতি বাতিল করেছে (যেমন পাসওয়ার্ড বদলালে)। পোস্ট '
            'করতে আবার কানেক্ট করুন।',
            size: 12.5,
          ),
        ],
        const SizedBox(height: 10),
        Obx(() {
          final busy = controller.busy.value == page.id;
          return Row(
            spacing: 8,
            children: [
              if (page.connected)
                Expanded(
                  child: AuthOutlineButton(
                    label: busy ? 'অপেক্ষা করুন…' : 'কানেকশন চেক',
                    onTap: busy ? null : () => controller.check(page),
                  ),
                ),
              Expanded(
                child: AuthOutlineButton(
                  label: 'ডিসকানেক্ট',
                  color: AppColors.redTextColor,
                  onTap: busy ? null : _disconnect,
                ),
              ),
            ],
          );
        }),
      ],
    ),
  );
}

class _Safety extends StatelessWidget {
  const _Safety();

  @override
  Widget build(BuildContext context) => HomeCard(
    accent: AppColors.greenTextColor,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const HomeCardTitle('আপনার নিরাপত্তা'),
        for (final text in const [
          'লগইন হয় Facebook-এর নিজের পেজে — আমরা আপনার Facebook পাসওয়ার্ড কখনো '
              'দেখি না।',
          'আমরা শুধু আপনার বাছাই করা পেজে পোস্ট করার অনুমতি নিই — আপনার প্রোফাইল, '
              'মেসেজ বা বন্ধুদের তথ্য নয়।',
          'অনুমতির কী (token) এনক্রিপ্ট করে আমাদের সার্ভারে রাখা হয়, কারো সাথে '
              'শেয়ার হয় না।',
          'যেকোনো সময় এখান থেকে, অথবা Facebook-এর Settings থেকে ডিসকানেক্ট করতে '
              'পারবেন।',
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  size: 16,
                  color: AppColors.greenTextColor,
                ),
                Expanded(child: HomeText(text, size: 12.5)),
              ],
            ),
          ),
      ],
    ),
  );
}
