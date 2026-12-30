import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../controller/learning_controller.dart';
import '../model/guideline.dart';

class GuidelineView extends GetView<LearningController> {
  const GuidelineView({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    key: const PageStorageKey('guideline'),
    padding: const EdgeInsets.all(12),
    children: [
      const HomeCardTitle('রিসেলার সেলস গাইডলাইন'),
      const HomeText(guidelineIntro, size: 13.5),
      const SizedBox(height: 14),
      for (final section in guideline)
        HomeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeCardTitle(section.title),
              for (final (index, part) in section.parts.indexed) ...[
                if (index > 0) const SizedBox(height: 14),
                _part(part),
              ],
            ],
          ),
        ),
    ],
  );

  Widget _part(GuidePart part) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (part.title.isNotEmpty)
        Text.rich(
          TextSpan(
            children: [
              if (part.icon.isNotEmpty)
                TextSpan(
                  text: '${part.icon}  ',
                  style: TextStyle(color: AppColors.golden),
                ),
              TextSpan(text: part.title),
            ],
          ),
          style: TextStyle(
            color: AppColors.homeTextColor1,
            fontSize: 14,
            height: 1.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      HomeText(part.text, size: 13.5),
      if (part.links.isNotEmpty) ...[
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final (label, path) in part.links)
              HomeSmallButton(label, onTap: () => controller.root.open(path)),
          ],
        ),
      ],
    ],
  );
}
