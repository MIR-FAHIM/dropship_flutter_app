import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../controller/root_dropshipper_controller.dart';
import '../../model/dropshipper_menu.dart';

/// Shown for a page the app does not have yet. The website has all of them.
class DropshipperPageSoon extends GetView<RootDropshipperController> {
  const DropshipperPageSoon({super.key, required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    final page = dropshipperPage(path);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryColor.withValues(alpha: 0.12),
              ),
              child: Icon(page.icon, size: 38, color: AppColors.primaryColor),
            ),
            const SizedBox(height: 16),
            Obx(
              () => Text(
                page.title(controller.inBangla.value),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.homeTextColor1,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'এই পেজটি শিগগিরই অ্যাপে আসছে। এখন ওয়েবসাইটে ব্যবহার করতে '
              'পারবেন; সেখানে একবার লগইন করতে হতে পারে।',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.homeTextColor3,
                fontSize: 13.5,
                height: 1.55,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: controller.openOnWebsite,
              icon: const Icon(Icons.open_in_new_rounded, size: 18),
              label: const Text('ওয়েবসাইটে খুলুন'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                foregroundColor: AppColors.textColorBlack,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
