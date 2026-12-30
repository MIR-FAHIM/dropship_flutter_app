import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../common/bangla.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../orders_dropshipper/view/widgets/order_bits.dart' show OrderTag;
import '../../products_dropshipper/model/product.dart' show plainNumber;
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/experts_controller.dart';
import '../model/ad_expert.dart';
import 'hire_page.dart';
import 'widgets/expert_parts.dart';

/// Name, level, experience and where they run ads.
class ExpertHead extends StatelessWidget {
  const ExpertHead(this.expert, {super.key});

  final AdExpert expert;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      CircleAvatar(
        radius: 22,
        backgroundColor: const Color(0xFF134E4A),
        child: Text(
          expert.name.characters.take(1).toString(),
          style: TextStyle(
            color: AppColors.primaryColor,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(
              expert.name,
              style: TextStyle(
                color: AppColors.homeTextColor1,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            HomeText(
              [
                'অ্যাড এক্সপার্ট',
                if (expert.years > 0)
                  '${banglaDigits(plainNumber(expert.years))} বছরের অভিজ্ঞতা',
              ].join(' · '),
              size: 12,
              color: AppColors.homeTextColor3,
            ),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (expert.level.isNotEmpty)
                  OrderTag(
                    ExpertWords.of(ExpertWords.levels, expert.level),
                    color: AppColors.golden,
                  ),
                for (final platform in expert.platforms)
                  OrderTag(
                    ExpertWords.of(ExpertWords.platforms, platform),
                    color: AppColors.accentBlue,
                  ),
                if (expert.spendBadge.isNotEmpty)
                  OrderTag(
                    '${expert.spendBadge} অ্যাড খরচ',
                    color: AppColors.greenTextColor,
                  ),
              ],
            ),
          ],
        ),
      ),
    ],
  );
}

class ExpertCard extends StatelessWidget {
  const ExpertCard(this.expert, {super.key});

  final AdExpert expert;

  @override
  Widget build(BuildContext context) => HomeCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: () => openExpertPage(context, expert),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ExpertHead(expert),
              const SizedBox(height: 10),
              HomeText(
                '${ExpertWords.of(ExpertWords.campaignTypes, expert.campaignType)}'
                ' · ${ExpertWords.of(ExpertWords.niches, expert.niche)}',
              ),
              const SizedBox(height: 6),
              AmountLine(
                'ডলার রেট',
                expert.price == null
                    ? '—'
                    : exactTaka(expert.price!.dollarRate),
                strong: true,
              ),
              AmountLine(
                'সার্ভিস চার্জ',
                expert.price?.shortFee ?? '—',
                strong: true,
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 12,
                children: [
                  ExpertStars(expert.stats),
                  if (expert.launchText.isNotEmpty)
                    HomeText('🕒 ${expert.launchText}', size: 12),
                  if (expert.proofCount > 0)
                    HomeText(
                      '🖼 ${banglaDigits(expert.proofCount)}টি প্রুফ',
                      size: 12,
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _HireButton(
          expert.openRequest,
          onAsk: () => openExpertPage(context, expert, withForm: true),
        ),
      ],
    ),
  );
}

class ServiceCard extends GetView<ExpertsController> {
  const ServiceCard(this.service, {super.key});

  final ExpertService service;

  @override
  Widget build(BuildContext context) => HomeCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: () => openServicePage(context, service),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              if (service.cover != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: ProductPhoto(service.cover, width: 400),
                  ),
                ),
              if (service.skill.isNotEmpty)
                HomeText(
                  ExpertWords.of(ExpertWords.skills, service.skill),
                  size: 12,
                  color: AppColors.primaryColor,
                ),
              Text(
                service.title,
                style: TextStyle(
                  color: AppColors.homeTextColor1,
                  fontSize: 15,
                  height: 1.35,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (service.summary.isNotEmpty) HomeText(service.summary),
              Wrap(
                spacing: 12,
                children: [
                  ExpertStars(service.stats),
                  HomeText(
                    '✅ ${banglaDigits(service.stats.completed)} অর্ডার কমপ্লিট',
                    size: 12,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Obx(
          () => _HireButton(
            controller.sentFor(service),
            onAsk: () => openServicePage(context, service, withForm: true),
          ),
        ),
      ],
    ),
  );
}

class _HireButton extends GetView<ExpertsController> {
  const _HireButton(this.sent, {required this.onAsk});

  /// The request that is open already, or null.
  final int? sent;
  final VoidCallback onAsk;

  @override
  Widget build(BuildContext context) => sent == null
      ? AuthButton(
          label: 'হায়ার করতে যোগাযোগ করুন',
          icon: Icons.chat_outlined,
          onTap: onAsk,
        )
      : AuthOutlineButton(
          label: 'রিকোয়েস্ট পাঠানো হয়েছে',
          icon: Icons.check_circle_outline_rounded,
          onTap: () => controller.openRequest(sent!),
        );
}
