import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../common/ask_first.dart';
import '../../common/bangla.dart';
import '../../common/number_step.dart';
import '../../common/page_contents.dart';
import '../../common/panel_page.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../products_dropshipper/view/product_details_sections.dart'
    show ProductFold;
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/claude_controller.dart';
import '../model/claude_texts.dart';

class ClaudeView extends GetView<ClaudeController> {
  const ClaudeView({super.key});

  Future<void> _disconnect() async {
    final yes = await askFirst(
      'Claude-এর সংযোগ বন্ধ করবেন?',
      text:
          'এরপর Claude আপনার অর্ডার বা ওয়ালেট দেখতে পারবে না। পরে আবার যুক্ত করা '
          'যাবে।',
      yes: 'সংযোগ বন্ধ করুন',
    );
    if (yes) await controller.disconnect();
  }

  @override
  Widget build(BuildContext context) => PanelPage(
    name: 'claude-ai',
    onRefresh: controller.load,
    slivers: [
      SliverToBoxAdapter(
        child: PageContents(
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const HomeText(
                    'আপনার নিজের Claude অ্যাকাউন্ট ResellerBrain-এর সাথে যুক্ত করুন। '
                    'তারপর পণ্য, অর্ডার, লাভ, ওয়ালেট ও নিজের ওয়েবসাইট কানেক্ট করা '
                    'নিয়ে চ্যাটেই প্রশ্ন করুন।',
                  ),
                  const SizedBox(height: 14),
                  ..._contents(),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );

  List<Widget> _contents() {
    if (controller.loading.value) return const [HomeLoadingRows(height: 90)];
    if (controller.problem.isNotEmpty) {
      return [
        ProductMessage(controller.problem.value, onRetry: controller.load),
      ];
    }
    if (!controller.canConnect) {
      return const [
        AuthBanner(
          'শুধু চালু থাকা ড্রপশিপার অ্যাকাউন্ট Claude-এর সাথে যুক্ত করা যায়।',
          tone: AuthTone.warning,
        ),
      ];
    }
    final connected = controller.connected;
    return [
      if (connected)
        _status()
      else
        const HomeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [HomeCardTitle('যেভাবে যুক্ত করবেন'), _Setup()],
          ),
        ),
      _questions(connected),
      if (connected)
        const HomeCard(
          padding: EdgeInsets.zero,
          child: ProductFold(
            title: 'আরেকটি Claude অ্যাকাউন্ট যুক্ত করার নিয়ম',
            child: _Setup(),
          ),
        ),
      HomeCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const HomeCardTitle('জেনে রাখুন'),
            for (final note in ClaudeTexts.notes)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: HomeText('• $note'),
              ),
            const SizedBox(height: 6),
            const AuthBanner(
              'পাসওয়ার্ড শুধু ResellerBrain-এর লগইন পেজে দিন, Claude-এর চ্যাটে কখনো '
              'নয়।',
              tone: AuthTone.info,
            ),
          ],
        ),
      ),
    ];
  }

  Widget _status() {
    final info = controller.info.value ?? const {};
    final used = info['last_used_at'];
    final closing = controller.closing.value;
    return HomeCard(
      accent: AppColors.greenTextColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeCardTitle(
            'Claude যুক্ত আছে',
            trailing: Icon(
              Icons.check_circle_rounded,
              color: AppColors.greenTextColor,
            ),
          ),
          HomeText(
            used == null
                ? 'যুক্ত হয়েছে: ${banglaDateTime(info['connected_at'])}'
                : 'শেষ ব্যবহার: ${banglaDateTime(used)}',
          ),
          const SizedBox(height: 10),
          AuthOutlineButton(
            label: closing ? 'অপেক্ষা করুন…' : 'সংযোগ বন্ধ করুন',
            icon: Icons.link_off_rounded,
            color: AppColors.redTextColor,
            onTap: closing ? null : _disconnect,
          ),
        ],
      ),
    );
  }

  Widget _questions(bool connected) => HomeCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeCardTitle(
          connected
              ? 'একটি প্রশ্ন বেছে নিন'
              : 'যুক্ত করার পর যা জিজ্ঞেস করতে পারবেন',
        ),
        if (connected)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: HomeText(
              'প্রশ্নে চাপলে সেটি কপি হবে এবং Claude খুলবে। চ্যাটে লেখা না এলে পেস্ট '
              'করুন।',
              size: 12.5,
            ),
          ),
        for (final (icon, question) in ClaudeTexts.questions)
          Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: connected ? () => controller.ask(question) : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  spacing: 12,
                  children: [
                    Icon(icon, size: 20, color: AppColors.primaryColor),
                    Expanded(child: HomeText(question)),
                    if (connected)
                      Icon(
                        Icons.open_in_new_rounded,
                        size: 16,
                        color: AppColors.homeTextColor3,
                      ),
                  ],
                ),
              ),
            ),
          ),
        if (connected)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: HomeText(
              'Claude আপনার তথ্য না দেখালে চ্যাটের + বাটন → Connectors থেকে '
              'ResellerBrain চালু করুন।',
              size: 12.5,
            ),
          ),
      ],
    ),
  );
}

/// How to add ResellerBrain in Claude, on a phone or on a computer.
class _Setup extends GetView<ClaudeController> {
  const _Setup();

  @override
  Widget build(BuildContext context) => Obx(() {
    final phone = controller.onPhone.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          children: [
            ProductChip(
              'মোবাইল অ্যাপ',
              selected: phone,
              onTap: () => controller.onPhone.value = true,
            ),
            ProductChip(
              'কম্পিউটার / ব্রাউজার',
              selected: !phone,
              onTap: () => controller.onPhone.value = false,
            ),
          ],
        ),
        const SizedBox(height: 14),
        NumberStep(
          1,
          'এই ঠিকানাটি কপি করুন',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              SelectableText(
                controller.address,
                style: TextStyle(
                  color: AppColors.accentBlue,
                  fontFamily: 'monospace',
                  fontSize: 12.5,
                ),
              ),
              HomeSmallButton('কপি করুন', onTap: controller.copyAddress),
            ],
          ),
        ),
        if (phone)
          for (final (index, step) in ClaudeTexts.phone.indexed)
            NumberStep(
              index + 2,
              step.title,
              text: step.text,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 260),
                  margin: const EdgeInsets.only(top: 6),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: AspectRatio(
                      aspectRatio: step.width / step.height,
                      child: Image.asset(
                        'assets/claude_app/${step.shot}.webp',
                        semanticLabel: 'Claude অ্যাপের স্ক্রিন: ${step.title}',
                      ),
                    ),
                  ),
                ),
              ),
            )
        else ...[
          NumberStep(
            2,
            'Claude-এ ঠিকানাটি যোগ করুন',
            text:
                'Add → Add custom connector চাপুন, ঠিকানাটি পেস্ট করে Continue দিন। '
                'নাম চাইলে ResellerBrain লিখুন। বাকি সব যেমন আছে রেখে Add চাপুন।',
            child: Align(
              alignment: Alignment.centerLeft,
              child: HomeSmallButton(
                'Claude খুলুন',
                onTap: controller.openSetup,
              ),
            ),
          ),
          const NumberStep(
            3,
            'লগইন করে অনুমতি দিন',
            text:
                'Connect চাপলে ResellerBrain-এর লগইন পেজ আসবে। আপনার মোবাইল নম্বর ও '
                'পাসওয়ার্ড দিন। শেষ হলে এই পেজে ফিরে আসুন, এখানে "যুক্ত আছে" দেখাবে।',
          ),
        ],
      ],
    );
  });
}
