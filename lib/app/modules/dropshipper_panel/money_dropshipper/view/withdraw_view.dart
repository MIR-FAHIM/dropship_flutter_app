import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/bangla.dart';
import '../../common/page_contents.dart';
import '../../common/panel_page.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../orders_dropshipper/view/widgets/order_bits.dart' show OrderTag;
import '../../products_dropshipper/model/product.dart' show taka;
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/withdraw_controller.dart';
import '../model/wallet.dart';
import 'widgets/money_parts.dart';

class WithdrawView extends GetView<WithdrawController> {
  const WithdrawView({super.key});

  @override
  Widget build(BuildContext context) => PanelPage(
    name: 'withdraw',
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
                  if (controller.loadProblem.isNotEmpty) ...[
                    AuthBanner(
                      controller.loadProblem.value,
                      child: HomeSmallButton(
                        'আবার চেষ্টা করুন',
                        onTap: controller.load,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  WalletCard(controller.wallet.value),
                  const _Form(),
                  HomeCardTitle(
                    'উইথড্র ইতিহাস',
                    trailing: HomeText(
                      'মোট ${banglaDigits(controller.history.value?.length)}টি',
                      size: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      Obx(_history),
    ],
  );

  Widget _history() {
    final rows = controller.history.value;
    if (rows == null) {
      return SliverToBoxAdapter(
        child: controller.loading.value
            ? const HomeLoadingRows(height: 90)
            : const SizedBox.shrink(),
      );
    }
    if (rows.isEmpty) {
      return const SliverToBoxAdapter(
        child: ProductMessage('এখনো কোনো উইথড্র রিকোয়েস্ট নেই।'),
      );
    }
    return SliverList.builder(
      itemCount: rows.length,
      itemBuilder: (_, index) => _request(rows[index]),
    );
  }

  Widget _request(WithdrawRequest request) => MoneyRow(
    title: '#${request.id} · ${request.bank}',
    amount: taka(request.amount),
    lines: [
      request.account,
      if (request.reference.isNotEmpty)
        'Reference: ${request.reference}'
      else
        request.note,
      shortDateTime(request.createdAt),
    ],
    tags: [
      OrderTag(
        request.status.capitalizeFirst ?? '—',
        color: switch (request.status) {
          'transferred' => AppColors.greenTextColor,
          'approved' => AppColors.accentBlue,
          'pending' => AppColors.golden,
          'rejected' => AppColors.redTextColor,
          _ => AppColors.homeTextColor3,
        },
      ),
    ],
  );
}

class _Form extends GetView<WithdrawController> {
  const _Form();

  @override
  Widget build(BuildContext context) => HomeCard(
    child: Obx(() {
      final available = controller.wallet.value?.available;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeCardTitle(
            'নতুন উইথড্র রিকোয়েস্ট',
            trailing: available != null && available > 0
                ? HomeSmallButton('সব টাকা', onTap: controller.takeAll)
                : null,
          ),
          AuthField(
            label: 'কত টাকা তুলবেন (৳)',
            isRequired: true,
            controller: controller.amountField,
            hint: 'যেমন: ৫০০',
            icon: Icons.payments_outlined,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            helper: available == null ? null : 'সর্বোচ্চ ${taka(available)}',
          ),
          const AuthLabel('কোন অ্যাকাউন্টে নেবেন', isRequired: true),
          _accounts(),
          if (controller.problem.isNotEmpty) ...[
            const SizedBox(height: 12),
            AuthBanner(controller.problem.value),
          ],
          const SizedBox(height: 14),
          AuthButton(
            label: 'উইথড্র নিশ্চিত করুন',
            loading: controller.sending.value,
            loadingLabel: 'পাঠানো হচ্ছে…',
            onTap: available == null || available <= 0
                ? null
                : controller.submit,
          ),
        ],
      );
    }),
  );

  Widget _accounts() {
    final saved = controller.saved;
    if (saved.loading.value) return const HomeLoadingRows(count: 1);
    if (saved.failed.value && saved.accounts.isEmpty) {
      return ProductMessage(
        'পেমেন্ট অ্যাকাউন্ট আনা যায়নি।',
        onRetry: saved.load,
      );
    }
    final chosen = controller.account;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (chosen == null)
          HomeText('কোনো সেভ করা অ্যাকাউন্ট নেই।', color: AppColors.golden),
        for (final account in saved.accounts)
          _AccountTile(
            title: account.title,
            text: [
              account.number,
              if (account.holder.isNotEmpty) account.holder,
            ].join(' · '),
            selected: account.id == chosen?.id,
            onTap: () => controller.choose(account),
          ),
        const SizedBox(height: 4),
        HomeSmallButton(
          '+ নতুন অ্যাকাউন্ট',
          onTap: () => controller.root.open(DropshipperPaths.paymentAccounts),
        ),
      ],
    );
  }
}

class _AccountTile extends StatelessWidget {
  const _AccountTile({
    required this.title,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected ? const Color(0xFF10312F) : const Color(0xFF0B111C),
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
            padding: const EdgeInsets.all(12),
            child: Row(
              spacing: 12,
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HomeText(title, color: AppColors.homeTextColor1),
                      HomeText(text, size: 12),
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
