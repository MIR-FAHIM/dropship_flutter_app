import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../../login/views/widgets/auth_widgets.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/choice_box.dart';
import '../../common/panel_sheet.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/share_page_controller.dart';
import '../model/feed_post.dart';

Future<void> showSharePageSheet(BuildContext context, FeedPost post) {
  Get.find<SharePageController>().start(post);
  return showPanelSheet<void>(context, _SharePageSheet(post));
}

class _SharePageSheet extends GetView<SharePageController> {
  const _SharePageSheet(this.post);

  final FeedPost post;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Obx(
      () => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const HomeCardTitle('Share to Your Facebook Page'),
          ..._body(context),
        ],
      ),
    ),
  );

  List<Widget> _body(BuildContext context) {
    final pages = controller.pages.value;
    final problem = controller.problem.value;
    if (pages == null) {
      return [
        problem.isEmpty
            ? const HomeLoadingRows()
            : ProductMessage(problem, onRetry: controller.load),
      ];
    }
    if (pages.isEmpty) {
      return [
        const AuthBanner(
          'সরাসরি আপনার পেজে পোস্ট করার জন্য প্রথমে আপনার ফেসবুক পেজটি ড্রপশিপ '
          'অ্যাকাউন্টের সাথে যুক্ত করুন।',
          title: 'কোনো ফেসবুক পেজ কানেক্ট করা নেই',
          tone: AuthTone.warning,
        ),
        AuthOutlineButton(
          label: 'Connect Facebook Page',
          icon: Icons.facebook_rounded,
          onTap: () {
            Navigator.pop(context);
            controller.root.open(DropshipperPaths.facebookPages);
          },
        ),
      ];
    }
    return [
      ChoiceBox<int>(
        label: 'Select Facebook Page',
        isRequired: true,
        hint: '-- Choose a Page --',
        value: controller.pageId.value,
        choices: {for (final page in pages) page.id: page.name},
        onChanged: controller.pageId.call,
      ),
      AuthField(
        label: 'Post Caption',
        controller: controller.caption,
        maxLines: 6,
        maxLength: 2000,
        keyboardType: TextInputType.multiline,
        textInputAction: TextInputAction.newline,
      ),
      if (post.photos.isNotEmpty)
        const AuthBanner(
          'এই পোস্টের প্রথম ছবি স্বয়ংক্রিয়ভাবে ফেসবুক পোস্টে যুক্ত হবে।',
          tone: AuthTone.info,
        ),
      if (problem.isNotEmpty) AuthBanner(problem),
      AuthButton(
        label: 'Post Now',
        loading: controller.sending.value,
        loadingLabel: 'Publishing...',
        icon: Icons.send_rounded,
        onTap: () async {
          final done = await controller.publish(post);
          if (!done) return;
          if (context.mounted) Navigator.pop(context);
          showLeadSnack('আপনার ফেসবুক পেজে সফলভাবে পোস্ট করা হয়েছে!');
        },
      ),
    ];
  }
}
