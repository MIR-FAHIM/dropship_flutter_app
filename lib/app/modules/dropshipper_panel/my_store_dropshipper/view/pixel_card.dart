import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../common/bangla.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../orders_dropshipper/view/widgets/order_bits.dart' show OrderTag;
import '../controller/store_profile_controller.dart';

/// Facebook Pixel of the shop, and the token our server uses to tell Facebook
/// about orders.
class PixelCard extends GetView<StoreProfileController> {
  const PixelCard({super.key});

  static const _help = [
    'business.facebook.com → Events Manager এ যান।',
    'বাম পাশে আপনার Pixel (Dataset) সিলেক্ট করুন। না থাকলে Connect data → Web '
        'দিয়ে নতুন বানান।',
    'Pixel নামের নিচে বা Settings ট্যাবে যে লম্বা সংখ্যা আছে সেটাই Pixel ID — '
        'কপি করে এখানে বসান।',
    'একই Settings পেজে নিচে Conversions API → Generate access token চাপুন, '
        'টোকেনটি কপি করে উপরের টোকেন ঘরে বসান, তারপর Save। টোকেন কাউকে দেবেন না।',
    'টেস্ট: Events Manager → Test events খুলে কোডটি নিয়ে উপরে “টেস্ট ইভেন্ট '
        'পাঠান” চাপুন। ব্রাউজার Pixel টেস্ট করতে প্রোডাক্ট পেজের লিংক দিয়ে পেজ '
        'খুলুন, অথবা Chrome-এ Meta Pixel Helper এক্সটেনশন ব্যবহার করুন।',
    'অ্যাড বানানোর সময় Website-এ প্রোডাক্ট পেজের লিংক দিন। Conversion event '
        'হিসেবে Purchase দিন; ফেক অর্ডার বেশি হলে কয়েক দিন ডেটা জমার পর Delivered '
        '(custom event) দিয়ে অপটিমাইজ করুন — Facebook তখন যারা সত্যি পার্সেল নেয় '
        'তাদের খুঁজবে।',
  ];

  @override
  Widget build(BuildContext context) => HomeCard(
    accent: AppColors.accentBlue,
    child: Obx(() {
      final on = controller.serverOn;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeCardTitle(
            'Facebook Pixel',
            trailing: controller.pixelConnected
                ? OrderTag('Pixel connected', color: AppColors.greenTextColor)
                : null,
          ),
          AuthField(
            label: 'Facebook Pixel ID',
            controller: controller.fields['facebook_pixel_id']!,
            hint: 'যেমন: 1234567890123456',
            keyboardType: TextInputType.number,
            onChanged: controller.pixelTyped,
            error: controller.pixelWrong
                ? 'শুধু Pixel ID-র সংখ্যাগুলো দিন (১০–২০ ডিজিট)। পুরো কোড পেস্ট '
                      'করবেন না।'
                : null,
            helper:
                'আপনার সব প্রোডাক্ট ল্যান্ডিং পেজ এই Pixel-এ PageView, '
                'ViewContent, InitiateCheckout ও Purchase পাঠাবে। ফাঁকা রাখলে '
                'Pixel বন্ধ থাকবে।',
          ),
          if (on)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: OrderTag(
                  'Server events on',
                  color: AppColors.greenTextColor,
                ),
              ),
            ),
          AuthField(
            label: 'Conversions API access token',
            note: '(ঐচ্ছিক, প্রস্তাবিত)',
            controller: controller.tokenField,
            obscure: true,
            enabled: !controller.clearToken.value,
            maxLength: 1000,
            hint: on
                ? 'টোকেন সেভ করা আছে — বদলাতে নতুন টোকেন দিন'
                : 'Events Manager থেকে access token পেস্ট করুন',
          ),
          const HomeText(
            'টোকেন দিলে অর্ডার হলেই আমাদের সার্ভার সরাসরি Facebook-এ Purchase '
            'পাঠাবে (ব্রাউজার ব্লক হলেও), আর কুরিয়ার ডেলিভারি করলে Delivered ইভেন্ট '
            'পাঠাবে। টোকেন সেভ করার পর আর দেখানো হয় না।',
            size: 12,
          ),
          if (controller.tokenSaved)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: AppColors.redTextColor,
              value: controller.clearToken.value,
              onChanged: (value) =>
                  controller.clearToken.value = value ?? false,
              title: HomeText(
                'সেভ করলে টোকেন মুছে ফেলুন (server events বন্ধ)',
                size: 12.5,
                color: AppColors.redTextColor,
              ),
            ),
          if (on && controller.id != null) ..._test(),
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              iconColor: AppColors.accentBlue,
              collapsedIconColor: AppColors.accentBlue,
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              childrenPadding: const EdgeInsets.only(bottom: 8),
              title: HomeText(
                'Pixel ID ও টোকেন কোথায় পাবো? কিভাবে টেস্ট করবো?',
                color: AppColors.accentBlue,
              ),
              children: [
                for (final (index, text) in _help.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: HomeText(
                      '${banglaDigits(index + 1)}. $text',
                      size: 12.5,
                    ),
                  ),
                HomeText(
                  'ড্রাফট (unpublished) পেজে Pixel চলে না। Delivered ইভেন্ট শুধু '
                  'সেই অর্ডারে যায় যেগুলো ResellerBrain-এ পাঠানো হয়েছে এবং কুরিয়ার '
                  'ডেলিভারি করেছে। অ্যাড থেকে আসা অর্ডারগুলো অর্ডার লিস্টে “Facebook '
                  'Ad” ট্যাগ দিয়ে দেখাবে।',
                  size: 12,
                  color: AppColors.homeTextColor3,
                ),
              ],
            ),
          ),
        ],
      );
    }),
  );

  List<Widget> _test() => [
    const SizedBox(height: 10),
    AuthField(
      label: 'কাজ করছে কিনা টেস্ট করুন',
      controller: controller.testField,
      hint: 'টেস্ট কোড, যেমন TEST12345',
      maxLength: 50,
      textInputAction: TextInputAction.done,
      helper:
          'Events Manager → আপনার Pixel → Test events → Server ট্যাবে যে কোড '
          'দেখায় সেটা দিন।',
    ),
    AuthOutlineButton(
      label: controller.testing.value ? 'পাঠানো হচ্ছে…' : 'টেস্ট ইভেন্ট পাঠান',
      icon: Icons.send_rounded,
      onTap: controller.testing.value ? null : controller.sendTest,
    ),
  ];
}
