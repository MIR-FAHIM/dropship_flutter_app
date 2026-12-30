import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/bangla.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../controller/hire_details_controller.dart';
import '../model/ad_expert.dart';
import '../model/hire.dart';
import '../model/hire_words.dart';
import 'widgets/expert_parts.dart';

/// "What happens now?": the step, whose turn it is and what to do.
class HireNowCard extends GetView<HireDetailsController> {
  const HireNowCard(this.hire, {super.key});

  final Hire hire;

  @override
  Widget build(BuildContext context) {
    final words = HireWords.of(hire);
    if (words == null) return const SizedBox.shrink();
    final next = hire.next!;
    return HomeCard(
      accent: next.isMine ? AppColors.golden : AppColors.primaryColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (next.step.isNotEmpty) _steps(next),
          if (next.who.isNotEmpty)
            HomeText(
              next.isMine
                  ? '✋ আপনার পালা'
                  : '🕒 অপেক্ষা: ${ExpertWords.of(HireWords.people, next.who)}',
              size: 12.5,
              color: next.isMine ? AppColors.golden : AppColors.homeTextColor3,
            ),
          HomeCardTitle(words.title),
          HomeText(words.text),
          const SizedBox(height: 10),
          if (hire.offer != null) Obx(() => _offer(hire.offer!)),
          if (hire.money?.toAgree != null) Obx(() => _total(hire.money!)),
          if (next.key == 'quiet')
            AuthOutlineButton(
              label: 'মেসেজ লিখুন',
              icon: Icons.edit_outlined,
              onTap: controller.messageFocus.requestFocus,
            ),
          if (hire.status == 'completed' && hire.rating == 0) Obx(_review),
          if (hire.isEnded)
            AuthOutlineButton(
              label: 'অন্য এক্সপার্ট দেখুন',
              onTap: () => controller.root.open(DropshipperPaths.hireExperts),
            ),
          if (words.tip.isNotEmpty) ...[
            const SizedBox(height: 8),
            HomeText(
              '💡 ${words.tip}',
              size: 12.5,
              color: AppColors.homeTextColor3,
            ),
          ],
        ],
      ),
    );
  }

  static Widget _steps(HireNext next) {
    final at = next.key == 'done'
        ? next.steps.length
        : next.steps.indexOf(next.step);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          for (final (index, step) in next.steps.indexed)
            Expanded(
              child: Column(
                spacing: 4,
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: index <= at
                        ? AppColors.primaryColor
                        : const Color(0xFF1E293B),
                    child: index < at
                        ? const Icon(
                            Icons.check_rounded,
                            size: 15,
                            color: Color(0xFF0B111C),
                          )
                        : Text(
                            banglaDigits(index + 1),
                            style: TextStyle(
                              color: index == at
                                  ? const Color(0xFF0B111C)
                                  : AppColors.homeTextColor3,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                  ),
                  Text(
                    ExpertWords.of(HireWords.steps, step),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: index == at
                          ? AppColors.homeTextColor1
                          : AppColors.homeTextColor3,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _offer(PriceOffer offer) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      HomeText(
        'নতুন এক্সপার্ট: ${offer.title}',
        size: 14,
        color: AppColors.homeTextColor1,
      ),
      const SizedBox(height: 8),
      if (offer.quote != null) PriceBox(offer.quote!),
      if (offer.estimate != null)
        EstimateBox(offer.estimate!, title: 'নতুন আনুমানিক মোট খরচ'),
      AuthButton(
        label: 'রাজি আছি',
        icon: Icons.check_rounded,
        loading: controller.busy.value,
        onTap: () => controller.answerPrice(true),
      ),
      const SizedBox(height: 8),
      AuthOutlineButton(
        label: 'না, অন্য কাউকে দিন',
        onTap: controller.busy.value
            ? null
            : () => controller.answerPrice(false),
      ),
    ],
  );

  Widget _total(HireMoney money) {
    final need = money.toAgree!;
    final busy = controller.busy.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExpertBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AmountLine(
                'অ্যাড বাজেট (${banglaUsd(need.usd)} × '
                '${exactTaka(money.dollarRate)})',
                exactTaka(need.ads),
              ),
              AmountLine('সার্ভিস চার্জ', exactTaka(need.fee)),
              AmountLine('মোট লক হবে', exactTaka(money.total), strong: true),
              if (money.status == 'locked')
                HomeText(
                  'এখন লক আছে ${exactTaka(money.lockedAds + money.lockedFee)}। '
                  'রাজি হলে নতুন মোট লক হবে।',
                  size: 12,
                ),
            ],
          ),
        ),
        for (final text in const [
          'কাজ শেষ হলে: অ্যাডের আসল খরচ আর সার্ভিস চার্জ কাটা হবে। বাকি টাকা আনলক '
              'হবে।',
          'মাঝপথে বন্ধ হলে: শুধু অ্যাডে যা খরচ হয়েছে সেটাই কাটা হবে। সার্ভিস চার্জ '
              'পুরোটা আনলক হবে।',
          'লক থাকা টাকা উইথড্র বা অর্ডারে ব্যবহার করা যাবে না।',
        ])
          HomeText('• $text', size: 12.5),
        const SizedBox(height: 12),
        if (money.total > 0 && money.shortBy > 0) ...[
          AuthBanner(
            'আপনার ব্যবহারযোগ্য ব্যালেন্স ${exactTaka(money.available)}। আরও '
            '${exactTaka(money.shortBy)} রিচার্জ করুন, তারপর এই পেজে ফিরে সম্মতি '
            'দিন।',
            tone: AuthTone.warning,
          ),
          AuthButton(
            label: 'রিচার্জ করুন',
            icon: Icons.account_balance_wallet_outlined,
            onTap: () => controller.root.open(DropshipperPaths.billing),
          ),
        ] else
          AuthButton(
            label: 'রাজি আছি, ${exactTaka(money.total)} লক করুন',
            icon: Icons.lock_outline_rounded,
            loading: busy,
            onTap: () => controller.agreeTotal(money.total),
          ),
      ],
    );
  }

  Widget _review() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          for (var star = 1; star <= 5; star++)
            IconButton(
              tooltip: '${banglaDigits(star)}/৫',
              onPressed: () => controller.rating.value = star,
              icon: Icon(
                star <= controller.rating.value
                    ? Icons.star_rounded
                    : Icons.star_border_rounded,
                size: 32,
                color: AppColors.golden,
              ),
            ),
        ],
      ),
      AuthField(
        label: 'কেমন কাজ করেছে?',
        note: '(ঐচ্ছিক)',
        controller: controller.reviewField,
        maxLines: 2,
        maxLength: 1500,
        keyboardType: TextInputType.multiline,
        textInputAction: TextInputAction.newline,
      ),
      AuthButton(
        label: 'রিভিউ দিন',
        icon: Icons.star_rounded,
        loading: controller.busy.value,
        onTap: controller.review,
      ),
    ],
  );
}
