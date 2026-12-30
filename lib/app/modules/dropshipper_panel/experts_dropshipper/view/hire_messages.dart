import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../../common/site_links.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../common/bangla.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../controller/hire_details_controller.dart';
import '../model/hire.dart';

/// The messages about a job, and a box to write one while it is open.
class HireMessages extends GetView<HireDetailsController> {
  const HireMessages(this.hire, {super.key});

  final Hire hire;

  @override
  Widget build(BuildContext context) => HomeCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeCardTitle(
          '${hire.viaAdmin ? 'ResellerBrain-এর সাথে মেসেজ' : 'কাজের আপডেট'} '
          '(${banglaDigits(hire.updates.length)})',
        ),
        if (hire.updates.isEmpty)
          HomeText(
            hire.viaAdmin ? 'এখনো কোনো মেসেজ নেই।' : 'এখনো কোনো আপডেট নেই।',
            color: AppColors.homeTextColor3,
          ),
        for (final update in hire.updates) _Message(update),
        if (hire.isOpen) ...[const SizedBox(height: 12), _box()],
      ],
    ),
  );

  Widget _box() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TextField(
        controller: controller.messageField,
        focusNode: controller.messageFocus,
        minLines: 2,
        maxLines: 6,
        maxLength: 3000,
        textCapitalization: TextCapitalization.sentences,
        style: authInputStyle,
        decoration: authDecoration(hint: 'বার্তা লিখুন…'),
      ),
      const SizedBox(height: 8),
      Obx(
        () => TextField(
          controller: controller.linkField,
          keyboardType: TextInputType.url,
          onChanged: (_) => controller.linkError.value = '',
          style: authInputStyle,
          decoration: authDecoration(
            hint: 'লিংক (রিপোর্ট, ড্রাইভ) — ঐচ্ছিক',
            icon: Icons.link_rounded,
            error: controller.linkError.isEmpty
                ? null
                : controller.linkError.value,
          ),
        ),
      ),
      const SizedBox(height: 10),
      Obx(
        () => AuthButton(
          label: 'পাঠান',
          icon: Icons.send_rounded,
          loading: controller.busy.value,
          onTap: controller.send,
        ),
      ),
    ],
  );
}

class _Message extends StatelessWidget {
  const _Message(this.update);

  final HireUpdate update;

  @override
  Widget build(BuildContext context) {
    final link = Uri.tryParse(update.link);
    return Align(
      alignment: update.isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(
          bottom: 10,
          left: update.isMine ? 32 : 0,
          right: update.isMine ? 0 : 32,
        ),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: update.isMine
              ? const Color(0xFF134E4A)
              : const Color(0xFF1A2333),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HomeText(
              [
                update.roleName,
                if (update.author.isNotEmpty &&
                    update.author != update.roleName)
                  update.author,
                shortDateTime(update.created, year: false),
              ].join(' · '),
              size: 11.5,
              color: AppColors.homeTextColor3,
            ),
            HomeText(update.text, color: AppColors.homeTextColor1),
            if (update.link.isNotEmpty && link != null)
              InkWell(
                onTap: () => SiteLinks.open(link),
                child: HomeText(
                  update.link,
                  size: 12.5,
                  color: AppColors.accentBlue,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
