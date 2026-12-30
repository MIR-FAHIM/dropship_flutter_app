import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../../common/site_links.dart';
import 'auth_widgets.dart';

/// Shown when the API answers "You need to activate your account".
void showAccountActivationSheet({
  required String message,
  required String identifier,
}) {
  Get.bottomSheet(
    AccountActivationSheet(message: message, identifier: identifier),
    isScrollControlled: true,
  );
}

class AccountActivationSheet extends StatelessWidget {
  const AccountActivationSheet({
    super.key,
    required this.message,
    required this.identifier,
  });

  final String message;
  final String identifier;

  bool get _isEmail => identifier.contains('@');

  void _openWhatsApp(BuildContext context) {
    Navigator.pop(context);
    SiteLinks.openWhatsApp(
      'Hello ResellerBrain Support Team,'
      '\n${_isEmail ? 'Email' : 'Phone'}: $identifier'
      '\nI received the message: "$message". Please help activate my account.',
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget line(String label, String value) => Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF090D13),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(color: AppColors.homeTextColor3, fontSize: 12.5),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: AppColors.homeTextColor1,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF101725),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'আসসালামু আলাইকুম!',
                style: TextStyle(
                  color: AppColors.homeTextColor1,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Welcome to ResellerBrain',
                style: TextStyle(color: AppColors.primaryColor, fontSize: 13),
              ),
              const SizedBox(height: 18),
              AuthBanner(
                'আপনার অ্যাকাউন্টটি সক্রিয় করতে অনুগ্রহ করে আমাদের অফিসিয়াল '
                'WhatsApp সাপোর্টে যোগাযোগ করুন। আমাদের সাপোর্ট টিম দ্রুত '
                'আপনার অ্যাকাউন্ট সক্রিয় করে দেবে।',
                title: message,
                tone: AuthTone.warning,
              ),
              line(
                _isEmail ? 'অ্যাকাউন্ট ইমেইল:' : 'মোবাইল নম্বর:',
                identifier,
              ),
              line('WhatsApp Support', SiteLinks.supportNumber),
              const SizedBox(height: 6),
              AuthButton(
                label: 'WhatsApp-এ যোগাযোগ করুন',
                onTap: () => _openWhatsApp(context),
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'পরে যোগাযোগ করব / বন্ধ করুন',
                  style: TextStyle(color: AppColors.homeTextColor3),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
