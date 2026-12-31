import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/Color.dart';
import '../../login/views/widgets/auth_widgets.dart';
import '../home_dropshipper/view/home_card.dart';
import '../orders_dropshipper/view/widgets/order_bits.dart' show CopyButton;
import '../products_dropshipper/view/widgets/product_parts.dart';

/// Money the dropshipper sent us by phone and tells us about: the admin checks
/// the Trx ID.
class MobilePayment {
  /// ResellerBrain's bKash payment number, as on the website.
  static const number = '01941606310';
  static const methods = {
    'bkash': 'bKash',
    'nagad': 'Nagad',
    'rocket': 'Rocket',
  };

  final method = 'bkash'.obs;
  final trxField = TextEditingController();
  final senderField = TextEditingController();

  String get trx => trxField.text.trim();

  Map<String, dynamic> get body => {
    'payment_method': method.value,
    'trx_id': trx,
    'sender_phone': senderField.text.trim(),
  };

  void clear() {
    method.value = 'bkash';
    trxField.clear();
    senderField.clear();
  }

  void dispose() {
    trxField.dispose();
    senderField.dispose();
  }
}

class MobilePaymentFields extends StatelessWidget {
  const MobilePaymentFields(
    this.payment, {
    super.key,
    required this.title,
    this.payTo = '',
    this.methods = MobilePayment.methods,
    this.summary,
  });

  final MobilePayment payment;

  /// Goes above our number: how much to pay to it.
  final String title;

  /// Our account for this method. Empty: our bKash number.
  final String payTo;

  /// key → name
  final Map<String, String> methods;

  /// Under the methods: what the chosen one costs.
  final Widget? summary;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      HomeText(title, color: AppColors.homeTextColor1),
      Row(
        children: [
          Flexible(
            child: Text(
              payTo.isEmpty ? MobilePayment.number : payTo,
              style: TextStyle(
                color: AppColors.primaryColor,
                fontSize: payTo.isEmpty ? 18 : 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          CopyButton(
            payTo.isEmpty ? MobilePayment.number : payTo,
            tooltip: payTo.isEmpty ? 'নম্বর কপি করুন' : 'কপি করুন',
          ),
        ],
      ),
      if (payTo.isEmpty)
        HomeText(
          'শুধু বিকাশ “Payment” করুন। “Send Money” করবেন না।',
          color: AppColors.redTextColor,
        ),
      const SizedBox(height: 12),
      const AuthLabel('যেটি দিয়ে পেমেন্ট করেছেন'),
      Obx(() {
        final method = payment.method.value;
        return Wrap(
          spacing: 8,
          children: [
            for (final MapEntry(:key, :value) in methods.entries)
              ProductChip(
                value,
                selected: method == key,
                onTap: () => payment.method.value = key,
              ),
          ],
        );
      }),
      ?summary,
      const SizedBox(height: 10),
      AuthField(
        label: 'সেন্ডার নম্বর',
        note: 'ঐচ্ছিক',
        controller: payment.senderField,
        hint: '01XXXXXXXXX',
        icon: Icons.phone_outlined,
        keyboardType: TextInputType.phone,
        maxLength: 30,
      ),
      AuthField(
        label: 'Transaction ID (Trx ID)',
        isRequired: true,
        controller: payment.trxField,
        hint: 'যেমন: BKL998811',
        icon: Icons.tag_rounded,
        maxLength: 100,
        textCapitalization: TextCapitalization.characters,
        textInputAction: TextInputAction.done,
      ),
    ],
  );
}
