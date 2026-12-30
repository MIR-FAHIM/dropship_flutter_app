import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../common/bangla.dart';
import '../../common/page_contents.dart';
import '../../common/panel_page.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../controller/facebook_choose_controller.dart';
import '../model/fb_page.dart';
import 'fb_parts.dart';

/// Step 2 after the Facebook login: which pages to connect.
class FacebookChooseView extends GetView<FacebookChooseController> {
  const FacebookChooseView({super.key});

  @override
  Widget build(BuildContext context) => PanelPage(
    name: 'facebook-choose',
    onRefresh: controller.load,
    slivers: [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: PageContents(child: Obx(_contents)),
        ),
      ),
    ],
  );

  Widget _contents() {
    if (controller.loading.value) return const HomeLoadingRows(height: 70);
    final problem = controller.problem.value;
    if (problem.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthBanner(problem, tone: AuthTone.warning),
          AuthOutlineButton(label: 'ঠিক আছে', onTap: controller.done),
        ],
      );
    }
    final picked = controller.picked.toSet();
    final saving = controller.saving.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeCard(
          accent: fbBlue,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const HomeCardTitle('ধাপ ২: কোন পেজ কানেক্ট করবেন?'),
              const HomeText(
                'যে পেজে প্রোডাক্ট পোস্ট করতে চান সেগুলোতে টিক দিন।',
              ),
              const SizedBox(height: 8),
              for (final page in controller.choices)
                _Choice(page, picked: picked.contains(page.id)),
            ],
          ),
        ),
        FbButton(
          picked.isEmpty
              ? 'পেজ বাছাই করুন'
              : '${banglaDigits(picked.length)}টি পেজ কানেক্ট করুন',
          icon: Icons.check_circle_outline_rounded,
          loading: saving,
          onTap: picked.isEmpty ? null : controller.save,
        ),
        const SizedBox(height: 10),
        AuthOutlineButton(
          label: 'বাতিল',
          onTap: saving ? null : controller.done,
        ),
      ],
    );
  }
}

class _Choice extends GetView<FacebookChooseController> {
  const _Choice(this.page, {required this.picked});

  final FbChoice page;
  final bool picked;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: page.canPost ? 1 : 0.6,
    child: Material(
      type: MaterialType.transparency,
      child: CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        activeColor: fbBlue,
        side: BorderSide(color: AppColors.homeTextColor3, width: 1.5),
        value: picked,
        onChanged: page.canPost ? (_) => controller.toggle(page) : null,
        secondary: FbAvatar(page.picture, page.name, size: 40),
        title: Text(
          page.name,
          style: TextStyle(
            color: AppColors.homeTextColor1,
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: HomeText(
          [
            if (page.category.isNotEmpty) page.category,
            if (page.connected) 'আগে থেকেই কানেক্টেড',
            if (!page.canPost) 'এই পেজে পোস্ট করার অনুমতি নেই',
          ].join(' · '),
          size: 12,
        ),
      ),
    ),
  );
}
