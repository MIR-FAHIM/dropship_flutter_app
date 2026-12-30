import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/bangla.dart';
import '../../common/page_contents.dart';
import '../../common/paged_rows.dart';
import '../../common/panel_page.dart';
import '../../common/seller_code_card.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../orders_dropshipper/view/widgets/order_bits.dart' show OrderTag;
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/team_dropshipper_controller.dart';
import '../model/seller_team.dart';

class MyTeamView extends GetView<TeamDropshipperController> {
  const MyTeamView({super.key});

  @override
  Widget build(BuildContext context) => PanelPage(
    name: 'my-team',
    scroll: controller.members.scroll,
    onRefresh: controller.load,
    slivers: [
      SliverToBoxAdapter(
        child: PageContents(
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Obx(_top),
          ),
        ),
      ),
      Obx(
        () => controller.team.value == null
            ? const SliverToBoxAdapter()
            : PagedSliver(
                controller.members,
                empty: () => const ProductMessage('এই লেভেলে এখনো কেউ নেই।'),
                builder: _MemberCard.new,
              ),
      ),
      const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.only(top: 8),
          child: AuthBanner(
            'টিমের বিক্রয় থেকে কমিশনের হিসাব শিগগিরই এখানে দেখা যাবে।',
            tone: AuthTone.info,
          ),
        ),
      ),
    ],
  );

  Widget _top() {
    final team = controller.team.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const HomeText(
          'সেলার টিম গড়ুন — আপনার কোড দিয়ে যোগ দেওয়া সেলাররা ৪ লেভেল পর্যন্ত '
          'আপনার টিমে থাকবে।',
          size: 13.5,
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () =>
                controller.root.open(DropshipperPaths.passiveIncome),
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            child: const Text('প্যাসিভ ইনকাম কীভাবে কাজ করে →'),
          ),
        ),
        if (team == null)
          controller.loading.value
              ? const HomeLoadingRows(height: 110)
              : ProductMessage(
                  'টিমের তথ্য আনা যায়নি। কিছুক্ষণ পর আবার চেষ্টা করুন।',
                  onRetry: controller.load,
                )
        else ...[
          if (team.code.isNotEmpty)
            SellerCodeCard(team.code, verified: team.verified),
          if (team.codeBlocked)
            const AuthBanner(
              'আপনার সেলার কোড এখন বন্ধ আছে। বিস্তারিত জানতে সাপোর্টে যোগাযোগ '
              'করুন।',
            )
          else if (!team.verified)
            _Progress(team),
          if (team.upline.isNotEmpty)
            HomeCard(
              padding: const EdgeInsets.all(12),
              child: HomeText('আপনি ${team.upline}-এর টিমের সদস্য'),
            ),
          _levels(team),
          HomeText(
            'মোট টিম: ${banglaNumber(team.size)} জন',
            size: 12.5,
            color: AppColors.homeTextColor3,
          ),
          const SizedBox(height: 16),
          HomeCardTitle(
            '${SellerTeam.levelNames[controller.level.value]}-এর সেলার',
          ),
        ],
      ],
    );
  }

  Widget _levels(SellerTeam team) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = constraints.maxWidth < 520 ? 2 : 4;
      final width = (constraints.maxWidth - 8 * (columns - 1)) / columns;
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final MapEntry(:key, :value) in SellerTeam.levelNames.entries)
            SizedBox(
              width: width,
              child: _LevelTile(
                value,
                team.levels[key] ?? 0,
                chosen: controller.level.value == key,
                onTap: () => controller.chooseLevel(key),
              ),
            ),
        ],
      );
    },
  );
}

class _LevelTile extends StatelessWidget {
  const _LevelTile(
    this.name,
    this.sellers, {
    required this.chosen,
    required this.onTap,
  });

  final String name;
  final int sellers;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: chosen,
    child: Material(
      color: chosen ? const Color(0xFF134E4A) : const Color(0xFF101725),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: chosen ? AppColors.primaryColor : const Color(0xFF1E293B),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeText(name, size: 12),
              Text(
                banglaNumber(sellers),
                style: TextStyle(
                  color: AppColors.homeTextColor1,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const HomeText('জন সেলার', size: 11.5),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Progress extends StatelessWidget {
  const _Progress(this.team);

  final SellerTeam team;

  @override
  Widget build(BuildContext context) {
    final need = banglaNumber(team.toVerify);
    return HomeCard(
      accent: AppColors.accentBlue,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeCardTitle(
            'ভেরিফাইড সেলার হতে আর ${banglaNumber(team.ordersLeft)}টি ডেলিভারি',
          ),
          HomeText(
            'আপনার অ্যাকাউন্ট থেকে $needটি অর্ডার সম্পূর্ণ ডেলিভারি হলে আপনি '
            'ভেরিফাইড সেলার হবেন। কোড শেয়ার করে টিম গড়া এখনই শুরু করতে পারেন; '
            'টিমের কমিশন চালু হলে তা ভেরিফাইড সেলারদের জন্য।',
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: team.toVerify == 0
                ? 0
                : (team.delivered / team.toVerify).clamp(0, 1),
            minHeight: 10,
            borderRadius: BorderRadius.circular(10),
            backgroundColor: const Color(0xFF1E293B),
            color: AppColors.accentBlue,
          ),
          const SizedBox(height: 4),
          Text(
            '${banglaNumber(team.delivered)} / $need ডেলিভারি',
            textAlign: TextAlign.end,
            style: TextStyle(
              color: AppColors.accentBlue,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard(this.member);

  final TeamMember member;

  @override
  Widget build(BuildContext context) => HomeCard(
    padding: const EdgeInsets.all(12),
    child: Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: const Color(0xFF134E4A),
          child: Text(
            member.name.characters.firstOrNull ?? '?',
            style: TextStyle(
              color: AppColors.primaryColor,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                spacing: 5,
                children: [
                  Flexible(
                    child: Text(
                      member.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.homeTextColor1,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (member.verified)
                    Icon(
                      Icons.verified_rounded,
                      size: 16,
                      color: AppColors.greenTextColor,
                      semanticLabel: 'ভেরিফাইড সেলার',
                    ),
                ],
              ),
              HomeText(
                [
                  if (member.phone.isNotEmpty) member.phone,
                  if (member.via.isNotEmpty) '${member.via}-এর মাধ্যমে',
                  'যোগ দিয়েছেন ${member.joined.isEmpty ? '—' : member.joined}',
                ].join(' · '),
                size: 12,
                color: AppColors.homeTextColor3,
              ),
              if (!member.active)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: OrderTag(
                    'অ্যাক্টিভেশন বাকি',
                    color: AppColors.homeTextColor3,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          children: [
            Text(
              banglaNumber(member.delivered),
              style: TextStyle(
                color: AppColors.homeTextColor1,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            HomeText('ডেলিভারি', size: 11, color: AppColors.homeTextColor3),
          ],
        ),
      ],
    ),
  );
}
