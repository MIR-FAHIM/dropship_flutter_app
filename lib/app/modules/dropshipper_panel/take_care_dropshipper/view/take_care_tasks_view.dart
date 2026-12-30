import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../../common/site_links.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../controller/take_care_controller.dart';
import '../model/take_care_case.dart';
import 'widgets/link_boxes.dart';

/// What to do before the team looks at their page.
class TakeCareTasksView extends GetView<TakeCareController> {
  const TakeCareTasksView(this.care, {super.key});

  final TakeCareCase care;

  static final _whatsApp = Uri.https('play.google.com', '/store/apps/details', {
    'id': 'com.whatsapp.w4b',
  });

  @override
  Widget build(BuildContext context) =>
      Column(children: [for (final task in care.tasks) _task(task)]);

  Widget _task(TakeCareTask task) {
    final below = switch (task.key) {
      'create_facebook_page' || 'submit_page_links' => _pages(task),
      'submit_ecommerce_link' => _site(),
      'install_whatsapp_business' => _install(task),
      _ => null,
    };
    return HomeCard(
      accent: task.done ? AppColors.greenTextColor : null,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 10,
            children: [
              Icon(
                task.done
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 22,
                color: task.done
                    ? AppColors.greenTextColor
                    : AppColors.homeTextColor3,
                semanticLabel: task.done ? 'Done' : 'To do',
              ),
              Expanded(
                child: Text(
                  task.label,
                  style: TextStyle(
                    color: AppColors.homeTextColor1,
                    fontSize: 14,
                    height: 1.4,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (below != null) ...[const SizedBox(height: 10), below],
        ],
      ),
    );
  }

  Widget _save(String label, Future<void> Function() onTap) => Obx(
    () => AuthOutlineButton(
      label: controller.saving.value ? 'সেভ হচ্ছে…' : label,
      onTap: controller.saving.value ? null : onTap,
    ),
  );

  Widget _pages(TakeCareTask task) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (task.key == 'create_facebook_page' && !task.done) ...[
        const HomeText(
          'পেজ খোলার নিয়ম জানতে লার্নিং ভিডিও দেখুন। পেজ খুলে লিংকটি এখানে দিন।',
        ),
        HomeSmallButton(
          'লার্নিং ভিডিও',
          onTap: () => controller.root.open(DropshipperPaths.learningVideo),
        ),
        const SizedBox(height: 8),
      ],
      LinkBoxes(controller.pages),
      const SizedBox(height: 6),
      _save('লিংক সেভ করুন', controller.savePages),
    ],
  );

  Widget _site() => Column(
    children: [
      TextField(
        controller: controller.siteField,
        keyboardType: TextInputType.url,
        autocorrect: false,
        maxLength: 500,
        style: authInputStyle,
        decoration: authDecoration(
          hint: 'myshop.com',
          icon: Icons.language_rounded,
        ),
      ),
      const SizedBox(height: 8),
      _save('সেভ করুন', controller.saveSite),
    ],
  );

  Widget _install(TakeCareTask task) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      HomeSmallButton(
        'ইনস্টল করুন (Play Store)',
        onTap: () => SiteLinks.open(_whatsApp),
      ),
      Obx(
        () => CheckboxListTile(
          value: task.done,
          onChanged: controller.saving.value
              ? null
              : (value) => controller.setWhatsAppInstalled(value ?? false),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          dense: true,
          activeColor: AppColors.primaryColor,
          title: HomeText('আমি ইনস্টল করেছি', color: AppColors.homeTextColor1),
        ),
      ),
    ],
  );
}
