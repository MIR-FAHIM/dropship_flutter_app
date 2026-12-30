import 'package:flutter/material.dart';

import '../../../../../common/Color.dart';
import '../../../common/bangla.dart';
import '../../../home_dropshipper/view/home_card.dart';

/// What happens after an order, until the profit can be withdrawn.
class OrderSteps extends StatelessWidget {
  const OrderSteps({super.key});

  static const _steps = [
    (
      'অর্ডার যাচাই',
      'ResellerBrain-এর অ্যাডমিন আপনার অর্ডারের তথ্য যাচাই করবেন।',
    ),
    (
      'ভেন্ডরকে অর্ডার দেওয়া',
      'যাচাই শেষে অ্যাডমিন ভেন্ডরকে অর্ডার দেবেন। ভেন্ডর পণ্য প্রস্তুত করবেন।',
    ),
    (
      'ডেলিভারি ও টাকা সংগ্রহ',
      'ডেলিভারি কোম্পানি কাস্টমারের কাছে পণ্য পৌঁছে দিয়ে COD-এর টাকা সংগ্রহ '
          'করবে।',
    ),
    (
      'ResellerBrain-এ টাকা জমা',
      'ডেলিভারি কোম্পানি সংগৃহীত টাকা ResellerBrain-এ পাঠাবে।',
    ),
    (
      'লাভ ব্যালেন্সে যোগ',
      'টাকা পাওয়ার পর আপনার লাভ ব্যালেন্সে যোগ হবে। তখন তা উত্তোলন করতে '
          'পারবেন।',
    ),
  ];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (index, (title, text)) in _steps.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 13,
                backgroundColor: const Color(0xFF134E4A),
                child: Text(
                  banglaDigits(index + 1),
                  style: const TextStyle(color: Colors.white, fontSize: 12.5),
                ),
              ),
              const SizedBox(width: 10),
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
      HomeText(
        'অর্ডার জমা থেকে লাভ যোগ হতে কমপক্ষে ৩ দিন লাগে। কুরিয়ারের দেরি হলে '
        'আরও সময় লাগতে পারে।',
        size: 12,
        color: AppColors.homeTextColor3,
      ),
    ],
  );
}
