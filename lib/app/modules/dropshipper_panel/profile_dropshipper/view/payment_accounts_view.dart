import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../controller/payment_accounts_controller.dart';
import '../model/payment_account.dart';

/// Saved bank and mobile wallet accounts for withdrawals.
class PaymentAccountsView extends GetView<PaymentAccountsController> {
  const PaymentAccountsView({super.key});

  void _openForm(BuildContext context, [PaymentAccount? account]) {
    account == null ? controller.startNew() : controller.startEdit(account);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: const Color(0xFF101725),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => const _AccountForm(),
    );
  }

  Future<void> _remove(BuildContext context, PaymentAccount account) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('অ্যাকাউন্ট মুছবেন?'),
        content: Text('${account.title} (${account.number}) মুছে ফেলা হবে।'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('না'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('মুছে ফেলুন'),
          ),
        ],
      ),
    );
    if (sure == true) await controller.remove(account);
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: controller.load,
      child: Obx(() {
        final accounts = controller.accounts.toList();
        return ListView(
          padding: const EdgeInsets.all(14),
          children: [
            const HomeCardTitle('উত্তোলনের অ্যাকাউন্ট'),
            HomeText(
              'উইথড্র করলে টাকা এই অ্যাকাউন্টে পাঠানো হবে।',
              color: AppColors.homeTextColor3,
            ),
            const SizedBox(height: 14),
            if (controller.loading.value)
              const HomeLoadingRows(count: 2, height: 76)
            else if (controller.failed.value && accounts.isEmpty)
              HomeCard(
                child: Column(
                  children: [
                    HomeText(
                      'অ্যাকাউন্টের তালিকা আনা যায়নি।',
                      color: AppColors.redTextColor,
                    ),
                    TextButton(
                      onPressed: controller.load,
                      child: const Text('আবার চেষ্টা করুন'),
                    ),
                  ],
                ),
              )
            else if (accounts.isEmpty)
              const HomeCard(child: HomeText('কোনো অ্যাকাউন্ট যোগ করা হয়নি।'))
            else
              for (final account in accounts) _tile(context, account),
            if (controller.methods.isNotEmpty)
              AuthOutlineButton(
                label: 'নতুন অ্যাকাউন্ট যোগ করুন',
                icon: Icons.add_rounded,
                onTap: () => _openForm(context),
              ),
          ],
        );
      }),
    );
  }

  Widget _tile(BuildContext context, PaymentAccount account) => HomeCard(
    padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
    child: Row(
      children: [
        Icon(
          account.isBank
              ? Icons.account_balance_rounded
              : Icons.phone_android_rounded,
          color: account.isBank
              ? AppColors.accentBlue
              : const Color(0xFFF472B6),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                account.title,
                style: TextStyle(
                  color: AppColors.homeTextColor1,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                account.number,
                style: TextStyle(
                  color: AppColors.homeTextColor2,
                  fontSize: 14,
                  letterSpacing: 0.6,
                ),
              ),
              HomeText(
                [
                  account.holder.isEmpty ? 'নাম দেওয়া হয়নি' : account.holder,
                  if (account.branch.isNotEmpty) 'ব্রাঞ্চ: ${account.branch}',
                  if (account.route.isNotEmpty) 'রাউটিং: ${account.route}',
                ].join(' · '),
                size: 12,
                color: AppColors.homeTextColor3,
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Edit',
          onPressed: () => _openForm(context, account),
          icon: Icon(Icons.edit_outlined, color: AppColors.homeTextColor2),
        ),
        IconButton(
          tooltip: 'Remove',
          onPressed: () => _remove(context, account),
          icon: Icon(
            Icons.delete_outline_rounded,
            color: AppColors.redTextColor,
          ),
        ),
      ],
    ),
  );
}

class _AccountForm extends GetView<PaymentAccountsController> {
  const _AccountForm();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        18,
        20,
        18,
        18 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Obx(() {
        final method = controller.method;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HomeCardTitle(
              controller.editingId.value == null
                  ? 'নতুন অ্যাকাউন্ট যোগ করুন'
                  : 'অ্যাকাউন্ট এডিট করুন',
            ),
            const AuthLabel('পেমেন্ট মেথড', isRequired: true),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final item in controller.methods)
                  ChoiceChip(
                    label: Text(item.name),
                    selected: item.id == method?.id,
                    onSelected: (_) {
                      controller.methodId.value = item.id;
                      controller.error.value = '';
                    },
                    showCheckmark: false,
                    backgroundColor: const Color(0xFF0B111C),
                    selectedColor: const Color(0xFF134E4A),
                    side: const BorderSide(color: Color(0xFF1E293B)),
                    labelStyle: TextStyle(
                      color: AppColors.homeTextColor1,
                      fontSize: 13,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            if (method != null && method.isBank) ...[
              AuthField(
                label: 'ব্যাংকের নাম',
                isRequired: true,
                controller: controller.bankName,
                hint: 'যেমন: Dutch-Bangla Bank',
              ),
              AuthField(
                label: 'অ্যাকাউন্টের নাম',
                isRequired: true,
                controller: controller.holder,
                hint: 'ব্যাংকে যে নামে অ্যাকাউন্ট খোলা',
              ),
              AuthField(
                label: 'অ্যাকাউন্ট নম্বর',
                isRequired: true,
                controller: controller.number,
                keyboardType: TextInputType.number,
              ),
              AuthField(label: 'ব্রাঞ্চ', controller: controller.branch),
              AuthField(
                label: 'রাউটিং নম্বর',
                controller: controller.route,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
              ),
            ] else if (method != null) ...[
              AuthField(
                label: '${method.name} নম্বর',
                isRequired: true,
                controller: controller.number,
                hint: '017XXXXXXXX',
                keyboardType: TextInputType.phone,
              ),
              AuthField(
                label: 'অ্যাকাউন্টের নাম',
                controller: controller.holder,
                hint: 'যে নামে অ্যাকাউন্ট রেজিস্টার করা (ঐচ্ছিক)',
                textInputAction: TextInputAction.done,
              ),
            ],
            if (controller.error.isNotEmpty) AuthBanner(controller.error.value),
            AuthButton(
              label: 'সেভ করুন',
              icon: Icons.check_rounded,
              loading: controller.saving.value,
              loadingLabel: 'সেভ হচ্ছে...',
              onTap: method == null
                  ? null
                  : () async {
                      if (await controller.save() && context.mounted) {
                        Navigator.pop(context);
                      }
                    },
            ),
          ],
        );
      }),
    );
  }
}
