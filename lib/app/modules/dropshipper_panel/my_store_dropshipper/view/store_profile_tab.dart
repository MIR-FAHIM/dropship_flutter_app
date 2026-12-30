import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../common/choice_box.dart';
import '../../common/page_contents.dart';
import '../../common/panel_page.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../orders_dropshipper/view/widgets/order_bits.dart' show OrderTag;
import '../../products_dropshipper/model/product.dart' show uploadUrl;
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/store_profile_controller.dart';
import 'my_store_view.dart';
import 'pixel_card.dart';

class StoreProfileTab extends GetView<StoreProfileController> {
  const StoreProfileTab({super.key});

  @override
  Widget build(BuildContext context) => PanelPage(
    name: 'store-profile',
    onRefresh: controller.load,
    slivers: [
      const StoreTabs(),
      SliverToBoxAdapter(child: PageContents(child: Obx(_contents))),
    ],
  );

  Widget _contents() {
    if (controller.loading.value) return const HomeLoadingRows(count: 6);
    if (controller.problem.isNotEmpty) {
      return ProductMessage(controller.problem.value, onRetry: controller.load);
    }
    final id = controller.id;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HomeCardTitle(
                'Store Profile',
                trailing: id == null
                    ? null
                    : OrderTag('Profile #$id', color: AppColors.greenTextColor),
              ),
              _field('Shop Name', 'shop_name', max: 255),
              const AuthLabel('Shop Logo'),
              _logo(),
              const SizedBox(height: 16),
              _field('Phone', 'phone', max: 50, type: TextInputType.phone),
              _field(
                'WhatsApp',
                'whatsapp',
                max: 50,
                type: TextInputType.phone,
              ),
              _field(
                'Facebook URL',
                'facebook_url',
                max: 255,
                type: TextInputType.url,
              ),
              _field('Website', 'website', max: 255, type: TextInputType.url),
            ],
          ),
        ),
        const PixelCard(),
        HomeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ChoiceBox(
                label: 'Theme',
                value: controller.theme.value,
                choices: {
                  ...StoreProfileController.themes,
                  controller.theme.value: controller.theme.value,
                },
                onChanged: controller.theme.call,
              ),
              ChoiceBox(
                label: 'Status',
                value: controller.status.value,
                choices: {
                  ...StoreProfileController.statuses,
                  controller.status.value: controller.status.value,
                },
                onChanged: controller.status.call,
              ),
              _field('Address', 'address', lines: 3),
              _field('Details', 'details', lines: 4),
              if (controller.errors.isNotEmpty)
                AuthBanner(controller.errors.join('\n')),
              AuthButton(
                label: id == null
                    ? 'Create Store Profile'
                    : 'Update Store Profile',
                icon: Icons.save_rounded,
                loading: controller.saving.value,
                loadingLabel: 'Saving…',
                onTap: controller.save,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _field(
    String label,
    String name, {
    int? max,
    int lines = 1,
    TextInputType? type,
  }) => AuthField(
    label: label,
    controller: controller.fields[name]!,
    maxLength: max,
    maxLines: lines,
    keyboardType: lines > 1 ? TextInputType.multiline : type,
    textInputAction: lines > 1 ? TextInputAction.newline : TextInputAction.next,
    textCapitalization: type == null
        ? TextCapitalization.sentences
        : TextCapitalization.none,
  );

  Widget _logo() {
    final chosen = controller.logo.value;
    final error = controller.logoError.value;
    final saved = uploadUrl({'file_name': controller.profile['logo']});
    return Material(
      color: const Color(0xFF090E17),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFF1E2B3E)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: controller.saving.value ? null : controller.chooseLogo,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            spacing: 12,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox.square(
                  dimension: 64,
                  child: chosen != null
                      ? Image.memory(
                          chosen.bytes,
                          fit: BoxFit.cover,
                          cacheWidth: 256,
                        )
                      : saved != null
                      ? ProductPhoto(saved, width: 64)
                      : ColoredBox(
                          color: const Color(0xFF1A2333),
                          child: Icon(
                            Icons.storefront_outlined,
                            color: AppColors.primaryColor,
                          ),
                        ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      chosen == null && saved == null
                          ? 'Choose a logo'
                          : 'Change logo',
                      style: TextStyle(
                        color: AppColors.primaryColor,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    HomeText(
                      error.isNotEmpty
                          ? error
                          : chosen == null
                          ? 'JPG, PNG or WebP · up to 5 MB'
                          : 'New logo: save to use it.',
                      size: 12,
                      color: error.isEmpty
                          ? AppColors.homeTextColor3
                          : AppColors.redTextColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
