import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/take_care_controller.dart';

/// Ready messages to ResellerBrain. WhatsApp opens with the text; the
/// dropshipper sends it there.
class TakeCareMessagesCard extends GetView<TakeCareController> {
  const TakeCareMessagesCard({super.key});

  @override
  Widget build(BuildContext context) => HomeCard(
    accent: AppColors.greenTextColor,
    child: Obx(() {
      final picked = controller.picked.value;
      final message = controller.message.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const HomeCardTitle('ResellerBrain-কে সরাসরি মেসেজ পাঠান'),
          const HomeText(
            'একটা মেসেজ বেছে নিন, দরকার হলে বদলে নিন — WhatsApp-এ খুলে যাবে, '
            'শুধু Send চাপবেন।',
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: [
              for (final message in controller.messages)
                ProductChip(
                  message.label,
                  selected: picked == message.key,
                  onTap: () => controller.pickMessage(message),
                ),
            ],
          ),
          if (picked != null) ...[
            const SizedBox(height: 10),
            TextField(
              controller: controller.messageField,
              onChanged: (text) => controller.message.value = text,
              minLines: 5,
              maxLines: 10,
              keyboardType: TextInputType.multiline,
              style: authInputStyle,
              decoration: authDecoration(),
            ),
            const SizedBox(height: 8),
            if (message.contains('___'))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: HomeText(
                  '“___” জায়গাটা পূরণ করে নিন।',
                  color: AppColors.golden,
                ),
              ),
            AuthOutlineButton(
              label: 'WhatsApp-এ পাঠান',
              icon: Icons.send_rounded,
              color: AppColors.greenTextColor,
              onTap: message.trim().isEmpty ? null : controller.sendMessage,
            ),
            TextButton(
              onPressed: () => controller.picked.value = null,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.homeTextColor3,
              ),
              child: const Text('বন্ধ'),
            ),
          ],
        ],
      );
    }),
  );
}
