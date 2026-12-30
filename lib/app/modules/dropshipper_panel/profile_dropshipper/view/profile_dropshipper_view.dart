import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../../common/custom_widget/app_version_label.dart';
import '../../../../common/site_links.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../../root/views/widgets/dropshipper_drawer.dart'
    show DropshipperSocialRow;
import '../../common/bangla.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../common/page_contents.dart';
import '../../common/seller_code_card.dart';
import '../controller/profile_dropshipper_controller.dart';

/// Who they are, what is still missing, their seller code, and every setting.
class ProfileDropshipperView extends GetView<ProfileDropshipperController> {
  const ProfileDropshipperView({super.key});

  @override
  Widget build(BuildContext context) {
    final open = controller.root.open;
    return RefreshIndicator(
      onRefresh: controller.refresh,
      child: SingleChildScrollView(
        key: const PageStorageKey('dropshipper-profile'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
        child: PageContents(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _Header(),
              const _Completion(),
              const _SellerCode(),
              _Group('প্রোফাইল', [
                _Item(
                  Icons.person_outline_rounded,
                  'ব্যক্তিগত তথ্য',
                  'নাম, শপ বা পেইজ নাম, ঠিকানা',
                  () => open(DropshipperPaths.profileInfo),
                ),
                _Item(
                  Icons.phone_outlined,
                  'যোগাযোগ',
                  'সাপোর্ট নাম্বার, WhatsApp, ইনভয়েস',
                  () => open(DropshipperPaths.profileContact),
                ),
                _Item(
                  Icons.account_balance_outlined,
                  'উত্তোলনের ব্যাংক/MFS',
                  'টাকা যে অ্যাকাউন্টে পাবেন',
                  () => open(DropshipperPaths.profileWithdrawal),
                ),
                _Item(
                  Icons.storefront_outlined,
                  'আমার স্টোর',
                  'স্টোর প্রোফাইল',
                  () => open(DropshipperPaths.storeProfile),
                ),
                _Item(
                  Icons.facebook_rounded,
                  'Facebook পেজ',
                  'পেজ কানেক্ট করুন',
                  () => open(DropshipperPaths.facebookPages),
                ),
              ]),
              _Group('নিরাপত্তা ও সাহায্য', [
                _Item(
                  Icons.key_rounded,
                  'পাসওয়ার্ড পরিবর্তন',
                  null,
                  () => open(DropshipperPaths.changePassword),
                ),
                _Item(
                  Icons.support_agent_rounded,
                  'সাপোর্ট টিকেট',
                  null,
                  () => open(DropshipperPaths.support),
                ),
                _Item(
                  Icons.privacy_tip_outlined,
                  'Privacy Policy',
                  null,
                  () => SiteLinks.openSite('/privacy-policy'),
                ),
                _Item(
                  Icons.description_outlined,
                  'Terms & Conditions',
                  null,
                  () => SiteLinks.openSite('/terms-and-conditions'),
                ),
              ]),
              Obx(
                () => _Group('অ্যাপ', [
                  _Item(
                    Icons.system_update_rounded,
                    controller.checkingUpdate.value
                        ? 'আপডেট দেখা হচ্ছে...'
                        : 'অ্যাপ আপডেট দেখুন',
                    'নতুন ভার্সন আছে কিনা দেখুন',
                    controller.checkForUpdate,
                  ),
                  _Item(
                    Icons.logout_rounded,
                    'লগ আউট',
                    null,
                    controller.root.logout,
                    color: AppColors.redTextColor,
                  ),
                ]),
              ),
              const DropshipperSocialRow(),
              const SizedBox(height: 14),
              const Center(child: AppVersionLabel()),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends GetView<ProfileDropshipperController> {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return HomeCard(
      accent: AppColors.primaryColor,
      child: Obx(() {
        final root = controller.root;
        final profile = controller.profile;
        final team = controller.team;
        final shop = '${profile['business_name'] ?? ''}'.trim();
        final joined = controller.joined;
        return Column(
          children: [
            Row(
              children: [
                _Avatar('${profile['avatar'] ?? ''}', root.initials),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              root.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.homeTextColor1,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                height: 1.25,
                              ),
                            ),
                          ),
                          if (controller.isVerified) ...[
                            const SizedBox(width: 6),
                            Icon(
                              Icons.verified_rounded,
                              size: 19,
                              color: AppColors.accentBlue,
                              semanticLabel: 'Verified',
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        shop.isEmpty ? 'শপ বা পেইজ নাম দেওয়া হয়নি' : shop,
                        style: TextStyle(
                          color: shop.isEmpty
                              ? AppColors.golden
                              : AppColors.primaryColor,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      HomeText(
                        [
                          root.phone,
                          root.email,
                        ].where((t) => t.isNotEmpty).join('\n'),
                        size: 12.5,
                        color: AppColors.homeTextColor3,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (team.isNotEmpty) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  _stat(
                    banglaNumber(asNumber(team['delivered_orders'])),
                    'সফল ডেলিভারি',
                  ),
                  _stat(banglaNumber(asNumber(team['team_size'])), 'টিম সদস্য'),
                  if (joined.isNotEmpty) _stat(joined, 'যোগ দিয়েছেন'),
                ],
              ),
            ],
          ],
        );
      }),
    );
  }

  Widget _stat(String value, String label) => Expanded(
    child: Column(
      children: [
        Text(
          value,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.homeTextColor1,
            fontSize: 14.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.homeTextColor3, fontSize: 11.5),
        ),
      ],
    ),
  );
}

class _Avatar extends StatelessWidget {
  const _Avatar(this.url, this.initials);

  final String url;
  final String initials;

  @override
  Widget build(BuildContext context) {
    final letters = Center(
      child: Text(
        initials,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 68,
        height: 68,
        color: const Color(0xFF0F766E),
        child: url.startsWith('http')
            ? Image.network(
                url,
                fit: BoxFit.cover,
                cacheWidth: 204,
                errorBuilder: (_, _, _) => letters,
              )
            : letters,
      ),
    );
  }
}

/// How complete the profile is and the next thing to do. Gone when complete.
class _Completion extends GetView<ProfileDropshipperController> {
  const _Completion();

  @override
  Widget build(BuildContext context) => Obx(() {
    if (controller.profile.isEmpty) {
      return controller.failed.value
          ? HomeCard(
              child: Row(
                children: [
                  Expanded(
                    child: HomeText(
                      'প্রোফাইল তথ্য লোড করা যায়নি।',
                      color: AppColors.redTextColor,
                    ),
                  ),
                  TextButton(
                    onPressed: controller.load,
                    child: const Text('আবার চেষ্টা করুন'),
                  ),
                ],
              ),
            )
          : const HomeLoadingRows(count: 1, height: 90);
    }
    final steps = controller.steps;
    final missing = steps.where((step) => !step.done).toList();
    if (missing.isEmpty) return const SizedBox.shrink();
    final done = (steps.length - missing.length) / steps.length;
    return HomeCard(
      accent: AppColors.golden,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HomeCardTitle(
            'প্রোফাইল ${banglaDigits((done * 100).round())}% সম্পূর্ণ',
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: done,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.1),
              color: AppColors.golden,
            ),
          ),
          const SizedBox(height: 8),
          for (final step in missing)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(step.icon, color: AppColors.golden, size: 22),
              title: Text(
                step.label,
                style: TextStyle(
                  color: AppColors.homeTextColor1,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: HomeText(
                step.why,
                size: 12,
                color: AppColors.homeTextColor3,
              ),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: AppColors.homeTextColor3,
              ),
              onTap: () => controller.root.open(step.path),
            ),
        ],
      ),
    );
  });
}

class _SellerCode extends GetView<ProfileDropshipperController> {
  const _SellerCode();

  @override
  Widget build(BuildContext context) => Obx(() {
    final team = controller.team;
    final code = '${team['seller_code'] ?? ''}';
    return code.isEmpty
        ? const SizedBox.shrink()
        : SellerCodeCard(
            code,
            verified: team['verified'] == true,
            ordersLeft: asNumber(team['orders_left']).toInt(),
          );
  });
}

class _Group extends StatelessWidget {
  const _Group(this.title, this.items);

  final String title;
  final List<_Item> items;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
        child: Text(
          title,
          style: TextStyle(
            color: AppColors.homeTextColor3,
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Material(
          color: const Color(0xFF101725),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFF1E293B)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(children: items),
        ),
      ),
    ],
  );
}

class _Item extends StatelessWidget {
  const _Item(this.icon, this.title, this.note, this.onTap, {this.color});

  final IconData icon;
  final String title;
  final String? note;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    dense: true,
    leading: Icon(icon, size: 21, color: color ?? AppColors.primaryColor),
    title: Text(
      title,
      style: TextStyle(
        color: color ?? AppColors.homeTextColor1,
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
    ),
    subtitle: note == null
        ? null
        : HomeText(note!, size: 12, color: AppColors.homeTextColor3),
    trailing: color != null
        ? null
        : Icon(Icons.chevron_right_rounded, color: AppColors.homeTextColor3),
  );
}
