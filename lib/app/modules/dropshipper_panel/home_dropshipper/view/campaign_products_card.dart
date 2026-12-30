import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/bangla.dart';
import '../controller/home_dropshipper_controller.dart';
import '../model/campaign_product.dart';
import 'home_card.dart';

/// Products the team asked this dropshipper to advertise. Hidden when none.
class CampaignProductsCard extends GetView<HomeDropshipperController> {
  const CampaignProductsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final items = controller.campaign.toList();
      if (items.isEmpty) return const SizedBox.shrink();
      final all = controller.showAllCampaign.value;
      final activity = Map.of(controller.activity);
      return HomeCard(
        accent: AppColors.greenTextColor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const HomeCardTitle('📣 আপনার জন্য ক্যাম্পেইন প্রোডাক্ট'),
            if (activity.isNotEmpty) _ActivityReport(activity),
            HomeText(
              'আমাদের টিম '
              '${items.length > 1 ? 'এই প্রোডাক্টগুলো' : 'এই প্রোডাক্ট'} দিয়ে '
              'অ্যাড চালানোর জন্য আপনাকে বেছে নিয়েছে।',
            ),
            const SizedBox(height: 12),
            for (final item in all ? items : items.take(2))
              _WhenSeen(
                key: ValueKey('campaign-${item.id}'),
                onSeen: () => controller.markSeen(item),
                child: _CampaignItem(item),
              ),
            if (items.length > 2)
              TextButton(
                onPressed: controller.showAllCampaign.toggle,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.greenTextColor,
                ),
                child: Text(
                  all
                      ? 'কম দেখুন'
                      : 'আরও ${banglaDigits(items.length - 2)}টি দেখুন',
                ),
              ),
          ],
        ),
      );
    });
  }
}

/// Their own last 30 days, so they see that we notice their effort. Zero
/// counts are left out.
class _ActivityReport extends StatelessWidget {
  const _ActivityReport(this.activity);

  final Map<String, dynamic> activity;

  @override
  Widget build(BuildContext context) {
    final lines = [
      ('active_days', 'দিন', 'সক্রিয় ছিলেন'),
      ('products_seen', 'টি', 'প্রোডাক্ট দেখেছেন'),
      ('content_taken', 'বার', 'ছবি, ভিডিও বা লেখা নিয়েছেন'),
      ('orders', 'টি', 'অর্ডার করেছেন'),
    ];
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF0B111C),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HomeText(
            'আপনার ResellerBrain-এর গত '
            '${banglaNumber(asNumber(activity['days']))} দিনের অ্যাক্টিভিটি '
            'আমরা বিশ্লেষণ করেছি। আপনার চেষ্টা আমাদের চোখে পড়েছে।',
            size: 12.5,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 18,
            runSpacing: 8,
            children: [
              for (final (key, unit, label) in lines)
                if (asNumber(activity[key]) > 0)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${banglaNumber(asNumber(activity[key]))} $unit',
                        style: TextStyle(
                          color: AppColors.greenTextColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        label,
                        style: TextStyle(
                          color: AppColors.homeTextColor3,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CampaignItem extends GetView<HomeDropshipperController> {
  const _CampaignItem(this.item);

  final CampaignProduct item;

  @override
  Widget build(BuildContext context) {
    final profit = item.profit;
    Widget price(String label, num value) => Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Text.rich(
        TextSpan(
          text: '$label ',
          children: [
            TextSpan(
              text: banglaTaka(value),
              style: TextStyle(
                color: AppColors.homeTextColor1,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        style: TextStyle(color: AppColors.homeTextColor3, fontSize: 12.5),
      ),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF0B111C),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => controller.openCampaignProduct(item),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: 76,
                    height: 76,
                    color: Colors.white.withValues(alpha: 0.06),
                    child: item.image == null || item.image!.isEmpty
                        ? const _NoImage()
                        : Image.network(
                            item.image!,
                            fit: BoxFit.cover,
                            cacheWidth: 230,
                            errorBuilder: (_, _, _) => const _NoImage(),
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.homeTextColor1,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                        ),
                      ),
                      price('আপনার কেনা দাম', item.yourPrice),
                      if (item.sellingPrice case final num selling)
                        price('কাস্টমার দেবে সর্বোচ্চ', selling),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (profit != null) ...[
            const SizedBox(height: 8),
            Text(
              'প্রতি পিসে লাভ ${banglaTaka(profit.outsideDhaka)} '
              '(ঢাকায় ${banglaTaka(profit.insideDhaka)})',
              style: TextStyle(
                color: AppColors.greenTextColor,
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
          if (item.yourViews > 1)
            HomeText(
              'আপনি এটি ${banglaNumber(item.yourViews)} বার দেখেছেন',
              size: 12,
              color: AppColors.homeTextColor3,
            ),
          if (!item.inStock)
            HomeText(
              'এখন স্টক নেই, অ্যাড চালানোর আগে জেনে নিন।',
              size: 12.5,
              color: AppColors.golden,
            ),
          if (item.answer == 'help')
            InkWell(
              onTap: () => controller.root.open(DropshipperPaths.takeCare),
              child: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: HomeText(
                  'আমাদের টিম আপনার সাথে যোগাযোগ করবে। তার আগে Take Care '
                  'ফর্মটি পূরণ করুন →',
                  size: 12.5,
                  color: AppColors.accentBlue,
                ),
              ),
            ),
          const SizedBox(height: 14),
          _Steps(item),
        ],
      ),
    );
  }
}

class _NoImage extends StatelessWidget {
  const _NoImage();

  @override
  Widget build(BuildContext context) =>
      Icon(Icons.inventory_2_outlined, color: AppColors.homeTextColor3);
}

/// Agree → take photos → switch the ad on → bring orders. Only the next step
/// has a big button.
class _Steps extends GetView<HomeDropshipperController> {
  const _Steps(this.item);

  final CampaignProduct item;

  static const _steps = [
    (Icons.rocket_launch_outlined, 'রাজি হোন'),
    (Icons.photo_library_outlined, 'ছবি নিন'),
    (Icons.campaign_outlined, 'অ্যাড চালু'),
    (Icons.shopping_bag_outlined, 'অর্ডার আনুন'),
  ];
  static const _hints = [
    'এই প্রোডাক্ট দিয়ে অ্যাড চালাতে চাইলে শুরু করুন।',
    'প্রোডাক্ট পেজ থেকে ছবি, ভিডিও ও ক্যাপশন নিন।',
    'Facebook-এ অ্যাড চালু করার পর এখানে জানান।',
    'আপনার অ্যাড চলছে। কাস্টমার পেলে প্রোডাক্ট পেজ থেকে অর্ডার করুন।',
  ];

  @override
  Widget build(BuildContext context) {
    final green = AppColors.greenTextColor;
    return Obx(() {
      final now = item.step(
        contentOpened: controller.contentOpened.contains(item.id),
      );
      final busy = controller.answering.value;
      VoidCallback? answer(String value) =>
          busy ? null : () => controller.answerCampaign(item, value);
      void content() => controller.openCampaignProduct(item, content: true);

      final (label, icon, action) = switch (now) {
        0 => ('আমি অ্যাড চালাব', _steps[0].$1, answer('run')),
        1 => ('ছবি ও ক্যাপশন নিন', _steps[1].$1, content),
        2 => ('অ্যাড চালু করেছি', _steps[2].$1, answer('running')),
        _ => (
          'অর্ডার করুন',
          _steps[3].$1,
          () => controller.openCampaignProduct(item),
        ),
      };

      Widget small(String text, Color color, VoidCallback? onTap) => TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: color,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          visualDensity: VisualDensity.compact,
        ),
        child: Text(text, style: const TextStyle(fontSize: 12.5)),
      );

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (index, (stepIcon, stepLabel)) in _steps.indexed)
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          _line(index > 0, index <= now),
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: index < now
                                  ? const Color(0xFF15803D)
                                  : const Color(0xFF101725),
                              border: Border.all(
                                width: index == now ? 2 : 1.2,
                                color: index <= now
                                    ? green
                                    : const Color(0xFF334155),
                              ),
                            ),
                            child: Icon(
                              index < now ? Icons.check_rounded : stepIcon,
                              size: 17,
                              color: index < now
                                  ? Colors.white
                                  : index == now
                                  ? green
                                  : AppColors.homeTextColor3,
                            ),
                          ),
                          _line(index < _steps.length - 1, index < now),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        stepLabel,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: index == now
                              ? green
                              : index < now
                              ? AppColors.homeTextColor1
                              : AppColors.homeTextColor3,
                          fontSize: 11.5,
                          fontWeight: index == now
                              ? FontWeight.w800
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          HomeText('ধাপ ${banglaDigits(now + 1)}: ${_hints[now]}'),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: action,
            icon: Icon(icon, size: 19),
            label: Text(
              label,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF15803D),
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(46),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          Wrap(
            children: [
              if (now == 1) small('অ্যাড চালু করেছি', green, answer('running')),
              if (now > 1) small('ছবি ও ক্যাপশন নিন', green, content),
              if (item.answer != 'help')
                small('সাহায্য লাগবে', AppColors.accentBlue, answer('help')),
              small(
                item.status == 'running' ? 'অ্যাড বন্ধ করেছি' : 'আগ্রহী না',
                AppColors.homeTextColor3,
                answer('no'),
              ),
            ],
          ),
        ],
      );
    });
  }

  Widget _line(bool visible, bool done) => Expanded(
    child: Container(
      height: 3,
      color: !visible
          ? Colors.transparent
          : done
          ? const Color(0xFF15803D)
          : const Color(0xFF334155),
    ),
  );
}

/// Calls [onSeen] once, when half of [child] has been on the screen.
class _WhenSeen extends StatefulWidget {
  const _WhenSeen({super.key, required this.onSeen, required this.child});

  final VoidCallback onSeen;
  final Widget child;

  @override
  State<_WhenSeen> createState() => _WhenSeenState();
}

class _WhenSeenState extends State<_WhenSeen> {
  ScrollPosition? _position;
  bool _done = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _position?.removeListener(_check);
    _position = Scrollable.maybeOf(context)?.position?..addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    super.dispose();
  }

  void _check() {
    if (_done || !mounted) return;
    final box = context.findRenderObject();
    final viewport = Scrollable.maybeOf(context)?.context.findRenderObject();
    if (box is! RenderBox || viewport is! RenderBox || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero, ancestor: viewport).dy;
    final shown =
        (top + box.size.height).clamp(0, viewport.size.height) -
        top.clamp(0, viewport.size.height);
    if (shown < box.size.height / 2) return;
    _done = true;
    _position?.removeListener(_check);
    widget.onSeen();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
