import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../controller/learning_controller.dart';

class FaqView extends GetView<LearningController> {
  const FaqView({super.key});

  @override
  Widget build(BuildContext context) => Obx(() {
    final open = controller.openQuestion.value;
    return ListView(
      key: const PageStorageKey('faq'),
      padding: const EdgeInsets.all(12),
      children: [
        for (final (index, item) in controller.questions.indexed)
          HomeCard(
            accent: open == index ? AppColors.primaryColor : null,
            padding: EdgeInsets.zero,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => controller.toggleQuestion(index),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        spacing: 10,
                        children: [
                          Expanded(
                            child: Text(
                              item.question,
                              style: TextStyle(
                                color: AppColors.homeTextColor1,
                                fontSize: 14,
                                height: 1.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Icon(
                            open == index
                                ? Icons.expand_less_rounded
                                : Icons.expand_more_rounded,
                            color: AppColors.homeTextColor3,
                          ),
                        ],
                      ),
                      if (open == index) ...[
                        const SizedBox(height: 8),
                        HomeText(item.answer, size: 13.5),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  });
}
