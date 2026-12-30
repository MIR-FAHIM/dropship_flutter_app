import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../common/bangla.dart';
import '../../common/page_contents.dart';
import '../../common/panel_page.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/take_care_controller.dart';
import '../model/take_care_case.dart';
import 'take_care_form_view.dart';
import 'take_care_messages_card.dart';
import 'take_care_tasks_view.dart';

class TakeCareView extends GetView<TakeCareController> {
  const TakeCareView({super.key});

  @override
  Widget build(BuildContext context) => PanelPage(
    name: 'take-care',
    scroll: controller.scroll,
    onRefresh: controller.load,
    slivers: [
      SliverToBoxAdapter(
        child: PageContents(
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HomeCard(
                  accent: const Color(0xFFEC4899),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HomeCardTitle('💗 Take Care'),
                      HomeText(
                        'ResellerBrain টিম আপনাকে হাতে-কলমে সাহায্য করবে প্রথম '
                        'সেল থেকে প্রফেশনাল ড্রপশিপার হওয়া পর্যন্ত।',
                      ),
                    ],
                  ),
                ),
                Obx(_contents),
              ],
            ),
          ),
        ),
      ),
    ],
  );

  Widget _contents() {
    if (controller.wrongAccount.value) return _wrongAccount();
    if (!controller.loaded.value) {
      return controller.loadProblem.isEmpty
          ? const HomeLoadingRows(height: 90)
          : ProductMessage(
              controller.loadProblem.value,
              onRetry: controller.load,
            );
    }
    final care = controller.care.value;
    if (care == null || controller.needsForm) return const TakeCareFormView();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (care.step >= 0) _Journey(care.step),
        if (care.message.isNotEmpty)
          AuthBanner(care.message, tone: AuthTone.info),
        if (care.stageNote.isNotEmpty)
          AuthBanner('টিমের নোট: ${care.stageNote}', tone: AuthTone.warning),
        if (care.showsTasks) TakeCareTasksView(care),
        const TakeCareMessagesCard(),
        Center(
          child: HomeSmallButton(
            'ফর্মের উত্তর পরিবর্তন করুন',
            onTap: controller.startEdit,
          ),
        ),
        const SizedBox(height: 14),
      ],
    );
  }

  Widget _wrongAccount() => HomeCard(
    accent: AppColors.golden,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const HomeCardTitle('এই ফর্মটি শুধু ড্রপশিপার অ্যাকাউন্টের জন্য'),
        HomeText(
          'আপনি এখন ${controller.root.name} অ্যাকাউন্টে লগইন আছেন। ফর্মটি পূরণ '
          'করতে আপনার ড্রপশিপার অ্যাকাউন্টে লগইন করুন।',
        ),
        const SizedBox(height: 14),
        AuthOutlineButton(
          label: 'ড্রপশিপার অ্যাকাউন্টে লগইন',
          icon: Icons.login_rounded,
          onTap: controller.root.logout,
        ),
      ],
    ),
  );
}

/// The five steps, with the one they are in.
class _Journey extends StatelessWidget {
  const _Journey(this.current);

  final int current;

  @override
  Widget build(BuildContext context) => HomeCard(
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (index, label) in TakeCareCase.journey.values.indexed)
          Expanded(
            child: Column(
              spacing: 6,
              children: [
                CircleAvatar(
                  radius: 15,
                  backgroundColor: index < current
                      ? const Color(0xFF166534)
                      : index == current
                      ? const Color(0xFFDB2777)
                      : const Color(0xFF1E293B),
                  child: index < current
                      ? const Icon(
                          Icons.check_rounded,
                          size: 17,
                          color: Colors.white,
                        )
                      : Text(
                          banglaDigits(index + 1),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: index == current
                        ? AppColors.homeTextColor1
                        : AppColors.homeTextColor3,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
