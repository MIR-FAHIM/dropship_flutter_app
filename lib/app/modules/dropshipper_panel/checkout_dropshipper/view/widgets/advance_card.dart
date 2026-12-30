import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../common/Color.dart';
import '../../../common/bangla.dart';
import '../../../home_dropshipper/view/home_card.dart';
import '../../../products_dropshipper/model/product.dart' show taka;
import '../../controller/checkout_controller.dart';

/// The deposit of a new dropshipper: how much, and from where.
class AdvanceCard extends GetView<CheckoutController> {
  const AdvanceCard({super.key, this.choose = false});

  /// Shows the ways to pay; else only what the rule is.
  final bool choose;

  @override
  Widget build(BuildContext context) => Obx(() {
    final rule = controller.advance.value;
    if (rule == null) {
      return controller.advanceFailed.value
          ? HomeCard(
              child: Row(
                children: [
                  const Expanded(
                    child: HomeText(
                      'রিলায়েবিলিটি ব্যালেন্সের তথ্য আনা যায়নি।',
                    ),
                  ),
                  HomeSmallButton(
                    'আবার চেষ্টা করুন',
                    onTap: controller.loadAdvance,
                  ),
                ],
              ),
            )
          : const SizedBox.shrink();
    }
    if (!rule.isNeeded) {
      return HomeCard(
        accent: AppColors.greenTextColor,
        child: const HomeText(
          'আপনার জন্য কোনো অগ্রিম রিলায়েবিলিটি ব্যালেন্স লাগবে না।',
        ),
      );
    }
    final deposit = controller.charge;
    final missing = rule.missing(deposit);
    return HomeCard(
      accent: AppColors.golden,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HomeCardTitle(
            'রিলায়েবিলিটি ব্যালেন্স',
            trailing: Text(
              '${banglaDigits(rule.delivered)}/'
              '${banglaDigits(rule.deliveredNeeded)} অর্ডার সম্পন্ন',
              style: TextStyle(
                color: AppColors.golden,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          HomeText(
            'প্রথম ${banglaDigits(rule.deliveredNeeded)}টি সফল অর্ডার পর্যন্ত '
            'প্রতি অর্ডারে ডেলিভারি চার্জের সমান টাকা জমা রাখতে হয়। এটি কোনো '
            'চার্জ নয়। ডেলিভারি সম্পন্ন হলে পুরো টাকা ফেরত পাবেন।',
          ),
          const SizedBox(height: 6),
          HomeText(
            'আপনার ওয়ালেটে আছে ${taka(rule.wallet)}'
            '${deposit > 0 ? ' · এই অর্ডারে লাগবে ${taka(deposit)}' : ''}',
            color: AppColors.homeTextColor1,
          ),
          if (choose && deposit > 0) ...[
            const SizedBox(height: 8),
            _Way(
              'পরে পরিশোধ (Pay Later)',
              missing > 0
                  ? '২৪ ঘণ্টার মধ্যে অর্ডারের পেজ থেকে দিন। ওয়ালেটের টাকা গণ্য '
                        'হবে, শুধু বাকি ${taka(missing)} রিচার্জ করলেই হবে।'
                  : '২৪ ঘণ্টার মধ্যে অর্ডারের পেজ থেকে দিন।',
              selected: !controller.payFromWallet.value,
              onTap: () => controller.payFromWallet.value = false,
            ),
            if (controller.isQuick)
              _Way(
                'এখনই ওয়ালেট থেকে',
                missing > 0
                    ? 'ওয়ালেটে যথেষ্ট টাকা নেই'
                    : 'ওয়ালেট থেকে ${taka(deposit)} জমা রাখা হবে',
                selected: controller.payFromWallet.value,
                onTap: missing > 0
                    ? null
                    : () => controller.payFromWallet.value = true,
              ),
          ],
        ],
      ),
    );
  });
}

class _Way extends StatelessWidget {
  const _Way(this.title, this.note, {required this.selected, this.onTap});

  final String title;
  final String note;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: const Color(0xFF0B111C),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: selected ? AppColors.primaryColor : const Color(0xFF1E293B),
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  size: 20,
                  color: selected
                      ? AppColors.primaryColor
                      : AppColors.homeTextColor3,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HomeText(
                        title,
                        color: onTap == null
                            ? AppColors.homeTextColor3
                            : AppColors.homeTextColor1,
                      ),
                      HomeText(note, size: 12, color: AppColors.homeTextColor3),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
