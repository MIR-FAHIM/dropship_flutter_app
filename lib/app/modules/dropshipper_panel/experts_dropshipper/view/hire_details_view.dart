import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../../common/site_links.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/ask_first.dart';
import '../../common/bangla.dart';
import '../../common/page_contents.dart';
import '../../common/panel_page.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/hire_details_controller.dart';
import '../model/ad_expert.dart';
import '../model/hire.dart';
import 'cancel_hire_dialog.dart';
import 'expert_details.dart';
import 'hire_messages.dart';
import 'hire_now_card.dart';
import 'my_hires_view.dart';
import 'widgets/expert_parts.dart';

/// One request to an expert, or the job it became.
class HireDetailsView extends GetView<HireDetailsController> {
  const HireDetailsView({super.key});

  @override
  Widget build(BuildContext context) => PanelPage(
    name: 'hire-details',
    onRefresh: controller.load,
    slivers: [
      SliverToBoxAdapter(
        child: PageContents(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HomeSmallButton(
                  '← সব কাজ',
                  onTap: () => controller.root.open(DropshipperPaths.myHires),
                ),
                const SizedBox(height: 12),
                Obx(_contents),
              ],
            ),
          ),
        ),
      ),
    ],
  );

  Widget _contents() {
    final hire = controller.hire.value;
    if (hire == null) {
      return controller.problem.isEmpty
          ? const HomeLoadingRows(count: 5, height: 70)
          : ProductMessage(controller.problem.value, onRetry: controller.load);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HireNowCard(hire),
        if (hire.money?.status.isNotEmpty ?? false) _Money(hire.money!),
        _Job(hire),
        HireMessages(hire),
      ],
    );
  }
}

/// What is locked in the wallet, or what was deducted at the end.
class _Money extends StatelessWidget {
  const _Money(this.money);

  final HireMoney money;

  @override
  Widget build(BuildContext context) => HomeCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: money.status == 'settled'
          ? [
              const HomeCardTitle('কাজের হিসাব'),
              AmountLine(
                'অ্যাডের আসল খরচ (${banglaUsd(money.spentUsd)})',
                exactTaka(money.chargedAds),
              ),
              AmountLine('সার্ভিস চার্জ', exactTaka(money.chargedFee)),
              AmountLine(
                'ওয়ালেট থেকে কাটা হয়েছে',
                exactTaka(money.chargedAds + money.chargedFee),
                strong: true,
              ),
              if (money.unlocked > 0)
                HomeText(
                  '${exactTaka(money.unlocked)} আনলক হয়েছে।',
                  color: AppColors.greenTextColor,
                ),
            ]
          : [
              const HomeCardTitle('ওয়ালেটে লক আছে'),
              AmountLine('অ্যাড বাজেট', exactTaka(money.lockedAds)),
              AmountLine('সার্ভিস চার্জ', exactTaka(money.lockedFee)),
              AmountLine(
                'মোট লক',
                exactTaka(money.lockedAds + money.lockedFee),
                strong: true,
              ),
              const SizedBox(height: 6),
              HomeText(
                'এ পর্যন্ত অ্যাডে খরচ (যাচাই করা): '
                '${banglaUsd(money.spentUsd)} = ${exactTaka(money.spent)}',
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  minHeight: 8,
                  value: money.lockedAds > 0
                      ? (money.spent / money.lockedAds).clamp(0, 1).toDouble()
                      : 0,
                  backgroundColor: const Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 6),
              HomeText(
                'এই টাকা এখনো আপনার ওয়ালেটেই আছে। কাজ শেষ হলে আসল খরচ কাটা হবে।',
                size: 12,
                color: AppColors.homeTextColor3,
              ),
            ],
    ),
  );
}

/// What was asked, the prices and the buttons to end it.
class _Job extends GetView<HireDetailsController> {
  const _Job(this.hire);

  final Hire hire;

  Future<void> _complete() async {
    final yes = await askFirst(
      'কাজটি কি সম্পন্ন হয়েছে?',
      text:
          'কাজ বুঝে পেয়ে থাকলে ‘হ্যাঁ’ চাপুন। এরপর কাজটি বন্ধ হবে এবং আপনি রেটিং '
          'দিতে পারবেন।',
      yes: 'হ্যাঁ, সম্পন্ন',
    );
    if (yes) await controller.complete();
  }

  Future<void> _cancel() async {
    final reason = await askToCancel(hire);
    if (reason != null) await controller.cancel(reason);
  }

  @override
  Widget build(BuildContext context) {
    final product = hire.product;
    final service = hire.service;
    return HomeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeCardTitle(hire.title),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              HireStatusTag(hire.status),
              if (hire.isQuiet)
                HomeText(
                  '৩+ দিন কোনো আপডেট নেই',
                  size: 12,
                  color: AppColors.golden,
                ),
            ],
          ),
          const SizedBox(height: 6),
          HomeText(
            [
              ExpertWords.of(ExpertWords.skills, hire.skill),
              'পাঠানো ${shortDateTime(hire.created)}',
              if (hire.budgetNote.isNotEmpty) '💵 ${hire.budgetNote}',
              if (hire.preferredTime.isNotEmpty) '🕒 ${hire.preferredTime}',
            ].join(' · '),
            size: 12,
            color: AppColors.homeTextColor3,
          ),
          const SizedBox(height: 10),
          HomeText(hire.brief, size: 14, color: AppColors.homeTextColor1),
          const SizedBox(height: 10),
          if (hire.details != null) ..._details(hire.details!),
          if (product != null) _product(product),
          if (hire.quote != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: HomeText(
                'রিকোয়েস্টের দিনের দাম: \$১ = '
                '${exactTaka(hire.quote!.dollarRate)} · সার্ভিস চার্জ '
                '${hire.quote!.feeText}',
                size: 12.5,
              ),
            ),
          if (hire.estimate != null) EstimateBox(hire.estimate!),
          if (hire.declineReason.isNotEmpty)
            HomeText(
              'প্রত্যাখ্যাত: ${hire.declineReason}',
              color: AppColors.redTextColor,
            ),
          if (hire.cancelReason.isNotEmpty)
            HomeText(
              'বাতিল করেছে ${hire.cancelledBy}: ${hire.cancelReason}',
              color: AppColors.redTextColor,
            ),
          if (hire.rating > 0)
            HomeText(
              '⭐ ${banglaDigits(hire.rating)}/৫'
              '${hire.review.isEmpty ? '' : ' — “${hire.review}”'}',
              color: AppColors.golden,
            ),
          if (service != null) _service(service),
          if (hire.partner != null) _partner(hire.partner!),
          if (hire.isOpen) Obx(_buttons),
        ],
      ),
    );
  }

  Widget _buttons() {
    final busy = controller.busy.value;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 8,
        alignment: WrapAlignment.end,
        children: [
          if (!(hire.money?.stopping ?? false))
            TextButton(
              onPressed: busy ? null : _cancel,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.redTextColor,
              ),
              child: Text(hire.isActive ? 'কাজ বন্ধ করুন' : 'বাতিল করুন'),
            ),
          if (hire.isActive && hire.money == null)
            FilledButton(
              onPressed: busy ? null : _complete,
              child: const Text('কাজ সম্পন্ন'),
            ),
        ],
      ),
    );
  }

  static List<Widget> _details(Map<String, dynamic> details) {
    String of(String key) => '${details[key] ?? ''}';
    Widget link(String name, String url) => FactLine(
      name,
      url,
      onTap: () {
        final uri = Uri.tryParse(url);
        if (uri != null) SiteLinks.open(uri);
      },
    );
    final daily = asNumber(details['daily_budget_usd']);
    final days = asNumber(details['days']);
    return [
      FactLine(
        'ক্যাম্পেইন',
        '${ExpertWords.of(ExpertWords.campaigns, of('campaign'))} · '
            '${ExpertWords.of(ExpertWords.platforms, of('platform'))}',
      ),
      FactLine('ক্যাটাগরি', ExpertWords.of(ExpertWords.niches, of('category'))),
      FactLine(
        'বাজেট',
        '${banglaUsd(daily)} × ${banglaDigits(days)} দিন = '
            '${banglaUsd(daily * days)}',
      ),
      if (of('video_link').isEmpty)
        FactLine('ভিডিও', ExpertWords.of(ExpertWords.videos, of('video')))
      else
        link('ভিডিও', of('video_link')),
      if (of('page_link').isNotEmpty) link('পেজ', of('page_link')),
      if (of('website_url').isNotEmpty) link('ওয়েবসাইট', of('website_url')),
      FactLine(
        'অভিজ্ঞতা',
        [
          ExpertWords.of(ExpertWords.experience, of('experience')),
          if (of('experience_note').isNotEmpty) of('experience_note'),
        ].join(' — '),
      ),
      const SizedBox(height: 10),
    ];
  }

  static Widget _product(AdProduct product) => ExpertBox(
    child: Row(
      spacing: 10,
      children: [
        if (product.image != null)
          SizedBox(
            width: 56,
            child: ZoomPhoto(
              product.image!,
              label: 'ছবি বড় করে দেখুন',
              ratio: 1,
              width: 56,
            ),
          ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeText('প্রোডাক্ট', size: 12, color: AppColors.homeTextColor3),
              HomeText(product.name, color: AppColors.homeTextColor1),
              if (product.isSourcing)
                HomeText(
                  'সোর্সিং রিকোয়েস্ট থেকে',
                  size: 12,
                  color: AppColors.homeTextColor3,
                ),
            ],
          ),
        ),
      ],
    ),
  );

  static Widget _service(ExpertService service) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: ExpertBox(
      child: Row(
        spacing: 10,
        children: [
          for (final photo in [service.cover, service.proof].nonNulls)
            SizedBox(
              width: 72,
              child: ZoomPhoto(photo, label: 'ছবি বড় করে দেখুন', width: 72),
            ),
          Expanded(
            child: HomeText(service.title, color: AppColors.homeTextColor1),
          ),
        ],
      ),
    ),
  );

  /// Only on old jobs that went straight to a person.
  Widget _partner(HirePartner partner) {
    final number = partner.whatsapp
        .replaceAll(RegExp(r'\D'), '')
        .replaceFirst(RegExp('^88'), '');
    return ExpertBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HomeText(
            '${partner.name}${partner.verified ? ' ✓ ভেরিফায়েড' : ''}',
            color: AppColors.homeTextColor1,
          ),
          if (!hire.contactShown)
            HomeText(
              '🔒 রিকোয়েস্ট গ্রহণ করলে যোগাযোগের তথ্য দেখাবে',
              size: 12,
              color: AppColors.homeTextColor3,
            )
          else
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (partner.phone.isNotEmpty)
                  HomeSmallButton(
                    partner.phone,
                    onTap: () =>
                        SiteLinks.open(Uri(scheme: 'tel', path: partner.phone)),
                  ),
                if (number.isNotEmpty)
                  HomeSmallButton(
                    'WhatsApp',
                    onTap: () =>
                        SiteLinks.open(Uri.https('wa.me', '/88$number')),
                  ),
                if (partner.email.isNotEmpty) HomeText(partner.email, size: 12),
              ],
            ),
        ],
      ),
    );
  }
}
