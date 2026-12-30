import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../common/ask_first.dart';
import '../../common/bangla.dart';
import '../../common/page_contents.dart';
import '../../common/panel_page.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../orders_dropshipper/view/widgets/order_bits.dart' show OrderTag;
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/partnership_controller.dart';

class PartnershipView extends GetView<PartnershipController> {
  const PartnershipView({super.key});

  Future<void> _end() async {
    final yes = await askFirst(
      'পার্টনারশিপ শেষ করবেন?',
      text: 'এই পদক্ষেপটি মার্কেটারের সাথে আপনার সংযোগ স্থায়ীভাবে শেষ করবে।',
      yes: 'হ্যাঁ, শেষ করুন',
    );
    if (yes) await controller.end();
  }

  @override
  Widget build(BuildContext context) => PanelPage(
    name: 'partnership',
    onRefresh: controller.load,
    slivers: [
      SliverToBoxAdapter(
        child: PageContents(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const HomeText(
                  'মার্কেটারের সাথে সংযুক্ত হন বা বিদ্যমান সংযোগ দেখুন',
                  size: 13.5,
                ),
                const SizedBox(height: 12),
                Obx(_contents),
              ],
            ),
          ),
        ),
      ),
    ],
  );

  Widget _contents() {
    if (controller.loading.value) return const HomeLoadingRows(height: 70);
    if (controller.partnership.isNotEmpty) return _marketer();
    if (controller.problem.isNotEmpty) {
      return ProductMessage(controller.problem.value, onRetry: controller.load);
    }
    return Column(
      children: [_code(), if (controller.found.isNotEmpty) _consent()],
    );
  }

  static List<Widget> _names(Map<String, dynamic> person) => [
    Text(
      '${person['name'] ?? '—'}',
      style: TextStyle(
        color: AppColors.homeTextColor1,
        fontSize: 17,
        fontWeight: FontWeight.w800,
      ),
    ),
    if ('${person['business_name'] ?? ''}'.isNotEmpty)
      HomeText('${person['business_name']}'),
  ];

  Widget _marketer() => HomeCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeCardTitle(
          'বর্তমান মার্কেটার',
          trailing: OrderTag('সক্রিয়', color: AppColors.greenTextColor),
        ),
        ..._names(asMap(controller.partnership['marketer'])),
        HomeText(
          'সংযুক্তির তারিখ: ${banglaDate(controller.partnership['accepted_at'])}',
          size: 12.5,
          color: AppColors.homeTextColor3,
        ),
        const SizedBox(height: 14),
        AuthOutlineButton(
          label: 'পার্টনারশিপ শেষ করুন',
          color: AppColors.redTextColor,
          onTap: controller.busy.value ? null : _end,
        ),
      ],
    ),
  );

  Widget _code() => HomeCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const HomeText(
          'আপনার মার্কেটারের রেফারেল কোড (যেমন RB-SCALEUP12) বা ইমেইলে পাওয়া '
          'ইনভাইটেশন কোড দিয়ে সংযুক্ত হন।',
        ),
        const SizedBox(height: 12),
        AuthField(
          label: 'কোড',
          controller: controller.codeField,
          hint: 'রেফারেল বা ইনভাইটেশন কোড লিখুন',
          error: controller.codeError.isEmpty
              ? null
              : controller.codeError.value,
          textInputAction: TextInputAction.done,
          onChanged: controller.typed,
        ),
        AuthButton(
          label: 'যাচাই করুন',
          loading: controller.checking.value,
          loadingLabel: 'যাচাই হচ্ছে...',
          onTap: controller.check,
        ),
      ],
    ),
  );

  Widget _consent() {
    final found = controller.found;
    final text = '${found['consent_text'] ?? ''}';
    return HomeCard(
      accent: AppColors.primaryColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const HomeCardTitle('মার্কেটারের তথ্য'),
          ..._names({
            'name': found['marketer_name'],
            'business_name': found['business_name'],
          }),
          if (text.isNotEmpty) ...[
            const SizedBox(height: 10),
            AuthBanner(text, tone: AuthTone.info),
          ],
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: AppColors.primaryColor,
            value: controller.consent.value,
            onChanged: (value) => controller.consent.value = value ?? false,
            title: const HomeText(
              'আমি সম্মত আছি যে এই মার্কেটার আমার অর্ডার কার্যক্রমের পারফরম্যান্স '
              'তথ্য দেখতে পারবেন।',
            ),
          ),
          const SizedBox(height: 8),
          AuthButton(
            label: 'পার্টনারশিপ গ্রহণ করুন',
            loading: controller.busy.value,
            loadingLabel: 'গ্রহণ হচ্ছে...',
            onTap: controller.consent.value ? controller.accept : null,
          ),
        ],
      ),
    );
  }
}
