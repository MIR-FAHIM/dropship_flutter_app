import 'package:flutter/material.dart';

import '../../../root/model/dropshipper_menu.dart';

/// One thing that makes the profile complete.
typedef ProfileStep = ({
  String label,
  String why,
  IconData icon,
  String path,
  bool done,
});

/// The steps, most useful first. [hasPaymentAccount] is null when the accounts
/// could not be loaded: that step is then left out instead of guessed.
List<ProfileStep> profileSteps(
  Map<String, dynamic> profile, {
  required bool? hasPaymentAccount,
}) {
  bool has(String key) => '${profile[key] ?? ''}'.trim().isNotEmpty;
  return [
    (
      label: 'শপ বা পেইজ নাম দিন',
      why: 'ইনভয়েসে আপনার এই নাম থাকবে।',
      icon: Icons.storefront_rounded,
      path: DropshipperPaths.profileInfo,
      done: has('business_name'),
    ),
    if (hasPaymentAccount != null)
      (
        label: 'টাকা উত্তোলনের অ্যাকাউন্ট যোগ করুন',
        why: 'লাভের টাকা এই অ্যাকাউন্টে পাবেন।',
        icon: Icons.account_balance_rounded,
        path: DropshipperPaths.profileWithdrawal,
        done: hasPaymentAccount,
      ),
    (
      label: 'সাপোর্ট নাম্বার দিন',
      why: 'ডেলিভারিম্যান কাস্টমারকে না পেলে আপনাকে কল করতে পারবে।',
      icon: Icons.support_agent_rounded,
      path: DropshipperPaths.profileContact,
      done: has('support_phone'),
    ),
    (
      label: 'WhatsApp নাম্বার দিন',
      why: 'আমাদের টিম সহজে আপনার সাথে যোগাযোগ করতে পারবে।',
      icon: Icons.chat_rounded,
      path: DropshipperPaths.profileContact,
      done: has('whatsapp_number'),
    ),
    (
      label: 'ঠিকানা দিন',
      why: 'আপনার প্রোফাইল সম্পূর্ণ থাকবে।',
      icon: Icons.location_on_rounded,
      path: DropshipperPaths.profileInfo,
      done: has('address'),
    ),
  ];
}
