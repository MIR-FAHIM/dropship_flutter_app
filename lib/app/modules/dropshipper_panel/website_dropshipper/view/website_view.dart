import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../../common/site_links.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/ask_first.dart';
import '../../common/bangla.dart';
import '../../common/number_step.dart';
import '../../common/page_contents.dart';
import '../../common/panel_page.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../orders_dropshipper/view/widgets/order_bits.dart' show OrderTag;
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/website_controller.dart';
import '../model/partner_store.dart';

/// Their own shop on their own domain, connected to ResellerBrain.
class WebsiteView extends GetView<WebsiteController> {
  const WebsiteView({super.key});

  @override
  Widget build(BuildContext context) => PanelPage(
    name: 'my-website',
    onRefresh: controller.load,
    slivers: [
      SliverToBoxAdapter(
        child: PageContents(
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Obx(() {
              if (controller.loading.value) {
                return const HomeLoadingRows(count: 5, height: 90);
              }
              if (controller.problem.isNotEmpty) {
                return ProductMessage(
                  controller.problem.value,
                  onRetry: controller.load,
                );
              }
              final store = controller.store.value;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _top(),
                  if (store != null) _status(store),
                  _Form(store),
                  _guide(),
                  _Keys(store),
                  _developer(),
                  _steps(),
                ],
              );
            }),
          ),
        ),
      ),
    ],
  );

  Widget _top() => HomeCard(
    accent: AppColors.accentBlue,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const HomeCardTitle('আমার নিজস্ব ওয়েবসাইট ও পার্টনার API'),
        const HomeText(
          'আপনার নিজস্ব ডোমেইনে চলা আলাদা ই-কমার্স ওয়েবসাইটের সাথে ResellerBrain '
          'সরাসরি কানেক্ট করুন। আপনার সাইটে কাস্টমার অর্ডার করলে অটোমেটিক্যালি '
          'ResellerBrain এ পৌঁছাবে এবং আমরা আপনার ব্র্যান্ড নামে কুরিয়ারে ক্যাশ অন '
          'ডেলিভারিতে পাঠিয়ে দেব।',
        ),
        const SizedBox(height: 8),
        HomeSmallButton(
          'ই-কমার্স ওয়েবসাইট সম্পর্কে জানুন',
          onTap: () => controller.root.open(DropshipperPaths.ecommerce),
        ),
      ],
    ),
  );

  Widget _status(PartnerStore store) => HomeCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        HomeCardTitle(store.name),
        OrderTag(
          store.active ? 'সক্রিয় (Connected)' : 'স্থগিত (Inactive)',
          color: store.active ? AppColors.greenTextColor : AppColors.golden,
        ),
        HomeText(
          store.lastSync == null
              ? 'এখনও কোনো রিকোয়েস্ট আসেনি (Waiting for first API request)'
              : 'সর্বশেষ সিঙ্কঃ ${banglaDateTime(store.lastSync)}',
          size: 12.5,
        ),
        if (store.url.isNotEmpty)
          HomeSmallButton('ওয়েবসাইটে যান', onTap: controller.openStore),
      ],
    ),
  );

  Widget _guide() => HomeCard(
    accent: AppColors.accentBlue,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const HomeCardTitle('ডেভেলপার গাইড'),
        const HomeText(
          'ওয়েবসাইট কীভাবে কানেক্ট করতে হয় তা এখানে লেখা আছে। লিংকটি আপনার '
          'ডেভেলপারকে পাঠান। বুঝতে সমস্যা হলে Claude AI-কে জিজ্ঞেস করুন।',
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            HomeSmallButton(
              'গাইড দেখুন',
              onTap: () => SiteLinks.open(Uri.parse(WebsiteController.guide)),
            ),
            HomeSmallButton('লিংক কপি করুন', onTap: controller.copyGuide),
            HomeSmallButton(
              'Claude AI',
              onTap: () => controller.root.open(DropshipperPaths.claudeAi),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _developer() => HomeCard(
    accent: AppColors.greenTextColor,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const HomeCardTitle(
          '👨‍💻 ওয়েবসাইট চালু ও পরিচালনায় ডেভেলপার সবসময় আপনার পাশে!',
        ),
        const HomeText(
          'আপনার ওয়েবসাইট সম্পূর্ণ সেটআপ, ডোমেন কানেক্ট, লোগো ও ব্যানার '
          'কনফিগারেশন এবং যেকোনো টেকনিক্যাল সহায়তায় আমাদের ডেডিকেটেড ডেভেলপার টিম '
          'সবসময় আপনার সাথে থাকবে। আপনার কোনো কোডিং বা টেকনিক্যাল অভিজ্ঞতার '
          'প্রয়োজন নেই — পুরো টেকনিক্যাল দিক আমরাই পরিচালনা করব!',
        ),
        const SizedBox(height: 12),
        AuthOutlineButton(
          label: 'WhatsApp: ${SiteLinks.supportNumber}',
          icon: Icons.chat_rounded,
          color: AppColors.greenTextColor,
          onTap: controller.askDeveloper,
        ),
      ],
    ),
  );

  Widget _steps() => const HomeCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeCardTitle('যেভাবে কাজ করে'),
        NumberStep(
          1,
          'স্টোরের নাম ও ডোমেন নির্বাচন',
          text:
              'আপনার স্টোরের নাম লিখুন এবং আপনার পছন্দের কাস্টম ডোমেন (যেমনঃ '
              'yourbrand.com) বা আমাদের ফ্রি সাবডোমেন নির্বাচন করুন। আমাদের টিম '
              'আপনার ডোমেন ফ্রি-তে পয়েন্ট করে দেবে।',
        ),
        NumberStep(
          2,
          'প্রোডাক্ট সিঙ্ক ও প্রফিট মার্জিন সেট',
          text:
              'ResellerBrain-এর সকল ট্রেন্ডিং ও পাইকারি প্রোডাক্ট রিয়েল-টাইমে আপনার '
              'ওয়েবসাইটে সিঙ্ক থাকবে। আপনার স্টোর অ্যাডমিন প্যানেল থেকে নিজের '
              'ইচ্ছামতো রিটেল প্রাইজ ও লাভ নির্ধারণ করুন।',
        ),
        NumberStep(
          3,
          'অটোমেটিক সেলস ও নো-রিস্ক ফুলফিলমেন্ট',
          text:
              'কাস্টমাররা আপনার সাইটে অর্ডার করলেই অর্ডার সরাসরি ফুলফিলমেন্টের জন্য '
              'চলে আসবে। প্যাকেজিং ও কুরিয়ার ডেলিভারি হবে আপনার ব্র্যান্ড নামে এবং '
              'প্রতি অর্ডারের লাভ সরাসরি আপনার ওয়ালেটে জমা হবে।',
        ),
      ],
    ),
  );
}

class _Form extends GetView<WebsiteController> {
  const _Form(this.store);

  final PartnerStore? store;

  @override
  Widget build(BuildContext context) => HomeCard(
    child: Obx(() {
      final errors = controller.errors;
      final testing = controller.testing.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const HomeCardTitle('স্টোর সেটিংস (Store Setup)'),
          AuthField(
            label: 'স্টোরের নাম (Store Name)',
            isRequired: true,
            controller: controller.nameField,
            hint: 'যেমনঃ Tanvir Gadget Shop',
            maxLength: 191,
            textCapitalization: TextCapitalization.words,
            error: errors['store_name'],
            helper:
                'এই নামটি পার্সেল প্যাকিং স্লিপে প্রেরক হিসেবে মুদ্রিত হবে।',
          ),
          AuthField(
            label: 'কাস্টম ডোমেইন (Custom Domain)',
            controller: controller.domainField,
            hint: 'যেমনঃ tanvirgadget.com',
            keyboardType: TextInputType.url,
            error: errors['store_domain'],
            helper:
                'আপনার নিজস্ব ডোমেইন বা সাবডোমেন এখানে লিখুন। DNS ও ডোমেন '
                'কানেকশনে আমাদের ডেডিকেটেড ডেভেলপার সরাসরি ফ্রি সহায়তা করবে।',
          ),
          AuthField(
            label: 'ওয়েবসাইট URL (Store URL)',
            controller: controller.urlField,
            hint: 'https://tanvirgadget.com',
            keyboardType: TextInputType.url,
            error: errors['store_url'],
          ),
          AuthField(
            label: 'Webhook URL (ঐচ্ছিক / Optional)',
            controller: controller.webhookField,
            hint: 'https://tanvirgadget.com/api/webhooks/resellerbrain',
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.done,
            error: errors['webhook_url'],
            helper:
                'অর্ডারের স্ট্যাটাস পরিবর্তন বা কুরিয়ার ডেলিভারি হলে এই লিংকে '
                'রিয়েল-টাইম নোটিফিকেশন যাবে।',
          ),
          if (store != null && store!.webhook.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AuthOutlineButton(
                label: testing ? 'টেস্টিং...' : 'টেস্ট পিং পাঠান',
                icon: Icons.send_rounded,
                onTap: testing ? null : controller.testWebhook,
              ),
            ),
          Material(
            type: MaterialType.transparency,
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeTrackColor: AppColors.primarydeepLightColor,
              value: controller.active.value,
              onChanged: (value) => controller.active.value = value,
              title: Text(
                'API সংযোগ স্ট্যাটাস',
                style: TextStyle(
                  color: AppColors.homeTextColor1,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: const HomeText(
                'অন থাকলে এই ওয়েবসাইটের মাধ্যমে প্রোডাক্ট ও অর্ডার সিঙ্ক হবে',
                size: 12,
              ),
            ),
          ),
          const SizedBox(height: 8),
          AuthButton(
            label: store == null
                ? 'API কী তৈরি ও সেভ করুন'
                : 'সেটিংস আপডেট করুন',
            loading: controller.saving.value,
            loadingLabel: 'সংরক্ষণ করা হচ্ছে...',
            icon: Icons.save_rounded,
            onTap: controller.save,
          ),
        ],
      );
    }),
  );
}

class _Keys extends GetView<WebsiteController> {
  const _Keys(this.store);

  final PartnerStore? store;

  Future<void> _renew() async {
    final yes = await askFirst(
      'আপনি কি নিশ্চিত?',
      text:
          'নতুন API Secret তৈরি করলে আপনার বর্তমান সিক্রেটটি তাত্ক্ষণিকভাবে অকার্যকর '
          'হয়ে যাবে। আপনার ওয়েবসাইটের কনফিগারেশনে নতুন সিক্রেটটি আপডেট না করা পর্যন্ত '
          'অর্ডার সিঙ্ক বন্ধ থাকবে।',
      yes: 'হ্যাঁ, নতুন তৈরি করুন',
    );
    if (yes) await controller.renewSecret();
  }

  @override
  Widget build(BuildContext context) {
    final store = this.store;
    return HomeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const HomeCardTitle('API ক্রেডেনশিয়ালস'),
          if (store == null)
            const HomeText(
              'এখনও কোনো কী তৈরি করা হয়নি। উপরের ফর্মে আপনার স্টোরের নাম লিখে '
              '"API কী তৈরি ও সেভ করুন" বাটনে চাপুন।',
            )
          else ...[
            const HomeText(
              'এই কী দিয়ে আপনার ওয়েবসাইট কানেক্ট হবে',
              size: 12.5,
            ),
            const SizedBox(height: 10),
            _key('API Key', 'Live API Key (Public)', store.key),
            Obx(() {
              final shown = controller.secretShown.value;
              return _key(
                'API Secret',
                'Live API Secret (Private)',
                store.secret,
                hidden: !shown,
                action: IconButton(
                  tooltip: shown ? 'হাইড করুন' : 'দেখান',
                  icon: Icon(
                    shown
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                    size: 20,
                    color: AppColors.homeTextColor2,
                  ),
                  onPressed: controller.secretShown.toggle,
                ),
              );
            }),
            if (store.webhookSecret.isNotEmpty)
              _key(
                'Webhook Secret',
                'Webhook Signing Secret',
                store.webhookSecret,
              ),
            const AuthBanner(
              'এই API Secret কারো সাথে শেয়ার করবেন না। এটি শুধুমাত্র আপনার '
              'সার্ভার-সাইড এনভায়রনমেন্টে সেভ রাখবেন।',
              tone: AuthTone.warning,
              title: 'নিরাপত্তা সতর্কতা',
            ),
            Obx(
              () => AuthOutlineButton(
                label: controller.renewing.value
                    ? 'অপেক্ষা করুন…'
                    : 'নতুন API Secret তৈরি করুন',
                icon: Icons.refresh_rounded,
                color: AppColors.redTextColor,
                onTap: controller.renewing.value ? null : _renew,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _key(
    String name,
    String label,
    String text, {
    bool hidden = false,
    Widget? action,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeText(label, size: 12),
        Row(
          children: [
            Expanded(
              child: Text(
                hidden ? '•' * 20 : text,
                maxLines: hidden ? 1 : 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.homeTextColor1,
                  fontFamily: 'monospace',
                  fontSize: 12.5,
                ),
              ),
            ),
            ?action,
            IconButton(
              tooltip: '$name কপি করুন',
              icon: Icon(
                Icons.copy_rounded,
                size: 18,
                color: AppColors.primaryColor,
              ),
              onPressed: () => controller.copyKey(name, text),
            ),
          ],
        ),
      ],
    ),
  );
}
