import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../../../common/Color.dart';
import '../../../common/site_links.dart';
import '../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../root/controller/root_dropshipper_controller.dart';
import '../home_dropshipper/view/home_card.dart';
import 'bangla.dart';

/// The dropshipper's own seller (referral) code with copy and share.
class SellerCodeCard extends StatelessWidget {
  const SellerCodeCard(
    this.code, {
    super.key,
    required this.verified,
    this.ordersLeft = 0,
  });

  final String code;
  final bool verified;

  /// Above 0: how many deliveries are left until they are verified.
  final int ordersLeft;

  String get _link => '${SiteLinks.site}/register?ref=$code';

  void _track(String event, [String? value]) =>
      Get.find<RootDropshipperController>().tracker.track(event, value: value);

  void _share() {
    _track('team.share');
    unawaited(
      SharePlus.instance.share(
        ShareParams(
          subject: 'ResellerBrain',
          text:
              'ResellerBrain-এ ফ্রি রেজিস্ট্রেশন করে রিসেলিং শুরু করুন। '
              'আমার সেলার কোড: $code\n$_link',
        ),
      ),
    );
  }

  Future<void> _copy({required bool link}) async {
    _track('team.copy_link', link ? 'link' : 'code');
    await Clipboard.setData(ClipboardData(text: link ? _link : code));
    showLeadSnack(link ? 'লিংক কপি হয়েছে' : 'কোড কপি হয়েছে');
  }

  @override
  Widget build(BuildContext context) => HomeCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeCardTitle(
          'আপনার সেলার (রেফারেল) কোড',
          trailing: verified
              ? Text(
                  '✓ ভেরিফাইড',
                  style: TextStyle(
                    color: AppColors.greenTextColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                )
              : null,
        ),
        SelectableText(
          code,
          style: TextStyle(
            color: AppColors.primaryColor,
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: 3,
          ),
        ),
        if (!verified && ordersLeft > 0)
          HomeText(
            'আর ${banglaNumber(ordersLeft)}টি সফল ডেলিভারি হলে ভেরিফাইড সেলার '
            'হবেন।',
            size: 12.5,
            color: AppColors.golden,
          ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            HomeSmallButton('শেয়ার করুন', onTap: _share),
            HomeSmallButton('লিংক কপি', onTap: () => _copy(link: true)),
            HomeSmallButton('কোড কপি', onTap: () => _copy(link: false)),
          ],
        ),
        const SizedBox(height: 8),
        HomeText(
          'এই লিংক বা কোড দিয়ে কেউ রেজিস্ট্রেশন করলে তিনি আপনার টিমে '
          'যুক্ত হবেন। কোড শুধু রেজিস্ট্রেশনের সময়ই দেওয়া যায়।',
          size: 12,
          color: AppColors.homeTextColor3,
        ),
      ],
    ),
  );
}
