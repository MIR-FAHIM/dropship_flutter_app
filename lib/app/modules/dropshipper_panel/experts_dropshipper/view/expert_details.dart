import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../common/bangla.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../orders_dropshipper/view/widgets/order_bits.dart' show OrderTag;
import '../../products_dropshipper/model/product.dart' show plainNumber;
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../model/ad_expert.dart';
import 'expert_cards.dart';
import 'widgets/expert_parts.dart';

class ServiceDetails extends StatelessWidget {
  const ServiceDetails(this.service, {super.key});

  final ExpertService service;

  @override
  Widget build(BuildContext context) => HomeCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        if (service.cover != null)
          ZoomPhoto(service.cover!, label: 'ছবি বড় করে দেখুন'),
        if (service.skill.isNotEmpty)
          HomeText(
            ExpertWords.of(ExpertWords.skills, service.skill),
            size: 12.5,
            color: AppColors.primaryColor,
          ),
        HomeCardTitle(service.title),
        Wrap(
          spacing: 14,
          children: [
            HomeText(
              '✅ ${banglaDigits(service.stats.completed)} অর্ডার কমপ্লিট',
            ),
            ExpertStars(service.stats),
          ],
        ),
        if (service.description.isNotEmpty) HomeText(service.description),
        if (service.proof != null) ...[
          const HomeCardTitle('🛡 কাজের স্ক্রিনশট'),
          ZoomPhoto(service.proof!, label: 'স্ক্রিনশট বড় করে দেখুন'),
        ],
      ],
    ),
  );
}

class ExpertDetails extends StatelessWidget {
  const ExpertDetails(this.expert, {super.key});

  final AdExpert expert;

  @override
  Widget build(BuildContext context) => HomeCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExpertHead(expert),
        const SizedBox(height: 14),
        if (expert.price != null) PriceBox(expert.price!),
        for (final (name, value) in [
          (
            'যে ক্যাম্পেইনে দক্ষ',
            ExpertWords.of(ExpertWords.campaignTypes, expert.campaignType),
          ),
          ('ক্যাটাগরি', ExpertWords.of(ExpertWords.niches, expert.niche)),
          (
            'শুরু হতে সময়',
            expert.launchText.isEmpty ? '—' : expert.launchText,
          ),
          (
            'সর্বনিম্ন বাজেট',
            expert.minDailyUsd > 0
                ? '${banglaUsd(expert.minDailyUsd)} / দিন'
                : '—',
          ),
        ])
          FactLine(name, value),
        const SizedBox(height: 6),
        Wrap(
          spacing: 12,
          children: [
            ExpertStars(expert.stats),
            HomeText(
              '${banglaDigits(expert.stats.completed)}টি কাজ সম্পন্ন',
              size: 12,
            ),
          ],
        ),
        ..._ticks('যা যা পাবেন', ExpertWords.capabilities, expert.capabilities),
        ..._ticks(
          'যে ট্র্যাকিং সেটআপ করতে পারে',
          ExpertWords.tracking,
          expert.tracking,
        ),
        if (expert.scalingNote.isNotEmpty) ...[
          const SizedBox(height: 14),
          const HomeCardTitle('বাজেট যেভাবে বাড়বে'),
          HomeText(expert.scalingNote),
        ],
        const SizedBox(height: 14),
        _Proofs(expert.proofs),
        const AuthBanner(
          'কথা ও পেমেন্ট সবই ResellerBrain-এর মাধ্যমে হবে। সরাসরি কাউকে টাকা দেবেন '
          'না।',
          tone: AuthTone.info,
        ),
      ],
    ),
  );

  static List<Widget> _ticks(
    String title,
    Map<String, String> words,
    List<String> has,
  ) => [
    if (words.keys.any(has.contains)) ...[
      const SizedBox(height: 14),
      HomeCardTitle(title),
      for (final MapEntry(:key, :value) in words.entries)
        if (has.contains(key)) HomeText('✓ $value'),
    ],
  ];
}

/// A name, and what it is, below each other when it is long.
class FactLine extends StatelessWidget {
  const FactLine(this.name, this.value, {super.key, this.onTap});

  final String name;
  final String value;

  /// For a link.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 112,
          child: HomeText(name, size: 12.5, color: AppColors.homeTextColor3),
        ),
        Expanded(
          child: InkWell(
            onTap: onTap,
            child: HomeText(
              value,
              color: onTap == null
                  ? AppColors.homeTextColor1
                  : AppColors.accentBlue,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Screenshots in three groups; results can be filtered by category.
class _Proofs extends StatelessWidget {
  _Proofs(this.proofs);

  final List<ExpertProof> proofs;
  final _niche = ''.obs;

  @override
  Widget build(BuildContext context) {
    if (proofs.isEmpty) {
      return HomeText(
        'এখনো কোনো স্ক্রিনশট নেই।',
        color: AppColors.homeTextColor3,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final kind in ExpertWords.proofKinds.keys)
          ..._group(kind, proofs.where((p) => p.kind == kind).toList()),
      ],
    );
  }

  List<Widget> _group(String kind, List<ExpertProof> all) {
    if (all.isEmpty) return const [];
    final title = HomeCardTitle('🛡 ${ExpertWords.proofKinds[kind]}');
    if (kind != 'result') return [title, ...all.map(_tile)];
    final niches = {
      for (final proof in all)
        if (proof.niche.isNotEmpty) proof.niche,
    };
    if (niches.length < 2) return [title, ...all.map(_tile)];
    return [
      title,
      Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 6,
              children: [
                for (final niche in ['', ...niches])
                  ProductChip(
                    niche.isEmpty
                        ? 'সব'
                        : ExpertWords.of(ExpertWords.niches, niche),
                    selected: _niche.value == niche,
                    onTap: () => _niche.value = niche,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            for (final proof in all)
              if (_niche.isEmpty || proof.niche == _niche.value) _tile(proof),
          ],
        ),
      ),
    ];
  }

  static Widget _tile(ExpertProof proof) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        if (proof.image != null) ZoomPhoto(proof.image!, label: proof.title),
        HomeText(
          proof.caption.isEmpty
              ? proof.title
              : '${proof.title} · ${proof.caption}',
        ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final text in [
              if (proof.campaign.isNotEmpty)
                ExpertWords.of(ExpertWords.proofCampaigns, proof.campaign),
              if (proof.niche.isNotEmpty)
                ExpertWords.of(ExpertWords.niches, proof.niche),
              for (final MapEntry(:key, :value) in proof.metrics.entries)
                '${ExpertWords.of(ExpertWords.metrics, key)}: '
                    '${banglaDigits(plainNumber(asNumber(value)))}',
            ])
              OrderTag(text, color: AppColors.homeTextColor2),
          ],
        ),
      ],
    ),
  );
}
