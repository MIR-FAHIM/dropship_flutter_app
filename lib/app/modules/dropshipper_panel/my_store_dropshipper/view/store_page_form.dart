import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../common/full_screen_form.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../products_dropshipper/model/product.dart';
import '../controller/store_page_form_controller.dart';
import '../model/store_page.dart';

/// Gives the saved page, or null when it was closed without saving.
Future<StorePage?> openStorePageForm(
  BuildContext context,
  Product product,
  StorePage? page,
) {
  Get.find<StorePageFormController>().start(product, page);
  return Navigator.of(context).push<StorePage>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => const StorePageForm(),
    ),
  );
}

class StorePageForm extends GetView<StorePageFormController> {
  const StorePageForm({super.key});

  Future<void> _save(BuildContext context) async {
    final saved = await controller.save();
    if (saved != null && context.mounted) Navigator.pop(context, saved);
  }

  @override
  Widget build(BuildContext context) => FullScreenForm(
    title: controller.page == null ? 'Make Product Page' : 'Edit Product Page',
    button: Obx(
      () => AuthButton(
        label: 'Save Product Page',
        icon: Icons.save_rounded,
        loading: controller.saving.value,
        loadingLabel: 'Saving…',
        onTap: () => _save(context),
      ),
    ),
    children: [
      const AuthBanner(
        'আপনার নিজের দামে এই প্রোডাক্ট লিংক কাস্টমারকে শেয়ার করুন। অর্ডার আপনার '
        'নিজস্ব স্টোরে আসবে, তারপর ভেরিফাই করে লজিস্টিক সম্পন্ন করার জন্য '
        'ResellerBrain-এ পাঠিয়ে দিন।',
        tone: AuthTone.info,
      ),
      HomeCard(
        child: Obx(
          () => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthField(
                label: 'Custom Title',
                controller: controller.titleField,
                maxLength: 255,
                textCapitalization: TextCapitalization.sentences,
              ),
              if (controller.page != null)
                AuthField(
                  label: 'Slug',
                  controller: controller.slugField,
                  maxLength: 255,
                  hint: 'Auto generate if empty',
                  helper: 'এটি বদলালে আগের লিংক আর কাজ করবে না।',
                ),
              _published(),
              AuthField(
                label: 'Your Selling Price',
                isRequired: true,
                controller: controller.priceField,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                error: controller.priceError.isEmpty
                    ? null
                    : controller.priceError.value,
                onChanged: controller.priceTyped,
              ),
              AuthField(
                label: 'Discount Price',
                controller: controller.discountField,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                error: controller.discountError.isEmpty
                    ? null
                    : controller.discountError.value,
                helper:
                    'Example: if your selling price is ৳1,000, set discount '
                    'price ৳900 to show a customer offer.',
                onChanged: controller.priceTyped,
              ),
              AuthField(
                label: 'Custom Description',
                controller: controller.textField,
                hint: 'Write product details...',
                maxLines: 10,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                textCapitalization: TextCapitalization.sentences,
                helper:
                    'লেখা না বদলালে আগের রং ও বোল্ড একই থাকবে। বদলালে সাধারণ লেখা '
                    'হিসেবে সেভ হবে।',
              ),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _published() {
    final on = controller.published.value;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        activeTrackColor: AppColors.primarydeepLightColor,
        value: on,
        onChanged: controller.published.call,
        title: HomeText(
          on ? 'Published (Live for customers)' : 'Draft (Preview mode only)',
          color: on ? AppColors.greenTextColor : AppColors.golden,
        ),
        subtitle: HomeText(
          on
              ? 'Anyone with the link can view and place orders.'
              : 'Only you can preview the page while logged in.',
          size: 12,
          color: AppColors.homeTextColor3,
        ),
      ),
    );
  }
}
