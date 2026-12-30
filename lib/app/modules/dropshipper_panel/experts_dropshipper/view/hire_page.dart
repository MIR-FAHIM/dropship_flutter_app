import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../common/bangla.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/hire_form_controller.dart';
import '../model/ad_expert.dart';
import 'expert_details.dart';
import 'hire_form.dart';

Future<void> openExpertPage(
  BuildContext context,
  AdExpert expert, {
  bool withForm = false,
}) {
  Get.find<HireFormController>().openExpert(expert, withForm: withForm);
  return _open(context);
}

Future<void> openServicePage(
  BuildContext context,
  ExpertService service, {
  bool withForm = false,
}) {
  Get.find<HireFormController>().openService(service, withForm: withForm);
  return _open(context);
}

Future<void> _open(BuildContext context) => Navigator.of(context).push<void>(
  MaterialPageRoute(fullscreenDialog: true, builder: (_) => const HirePage()),
);

/// One expert or service: the request on top, what they do below.
class HirePage extends GetView<HireFormController> {
  const HirePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF0B111C),
    appBar: AppBar(
      backgroundColor: const Color(0xFF101725),
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      title: const Text(
        'ResellerBrain ভেরিফায়েড এক্সপার্ট',
        style: TextStyle(color: Colors.white, fontSize: 15),
      ),
    ),
    body: SafeArea(
      child: SingleChildScrollView(
        controller: controller.scroll,
        padding: const EdgeInsets.all(12),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (controller.sent.value != null)
                    const _Sent()
                  else if (controller.asking.value)
                    const HireForm(),
                  _about(),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
    bottomNavigationBar: Obx(
      () => controller.sent.value != null || controller.asking.value
          ? const SizedBox.shrink()
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: AuthButton(
                  label: 'হায়ার করতে যোগাযোগ করুন',
                  icon: Icons.chat_outlined,
                  onTap: controller.ask,
                ),
              ),
            ),
    ),
  );

  Widget _about() {
    final service = controller.service;
    if (service != null) return ServiceDetails(service);
    if (controller.loadingExpert.value) {
      return const HomeLoadingRows(count: 5, height: 70);
    }
    return controller.expertProblem.isEmpty
        ? ExpertDetails(controller.expert.value!)
        : ProductMessage(
            controller.expertProblem.value,
            onRetry: controller.loadExpert,
          );
  }
}

class _Sent extends GetView<HireFormController> {
  const _Sent();

  @override
  Widget build(BuildContext context) => HomeCard(
    accent: AppColors.greenTextColor,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const HomeCardTitle('✅ আপনার রিকোয়েস্ট পাঠানো হয়েছে'),
        const HomeText('এরপর যা হবে:'),
        for (final (index, text) in [
          'ResellerBrain আপনাকে ফোন বা মেসেজ দেবে।',
          'আমরা এক্সপার্টকে কাজ দেব।',
          controller.expert.value == null
              ? 'দাম ঠিক হলে কাজ শুরু হবে।'
              : 'আপনি মোট খরচ দেখে সম্মতি দেবেন, তারপর কাজ শুরু হবে।',
        ].indexed)
          HomeText('${banglaDigits(index + 1)}. $text'),
        const SizedBox(height: 12),
        AuthButton(
          label: 'রিকোয়েস্ট ও মেসেজ দেখুন',
          onTap: () {
            final request = controller.sent.value!;
            Navigator.pop(context);
            controller.list.openRequest(request);
          },
        ),
      ],
    ),
  );
}
