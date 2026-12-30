import 'package:flutter/material.dart';

import '../../../common/Color.dart';
import '../../../common/site_links.dart';
import '../../login/views/widgets/auth_widgets.dart';

class RegisterSuccessDialog extends StatelessWidget {
  const RegisterSuccessDialog({
    super.key,
    required this.name,
    required this.email,
    required this.phone,
    required this.approved,
    required this.onLogin,
  });

  final String name;
  final String email;
  final String phone;

  /// Approved automatically: they can log in now.
  final bool approved;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    Widget row(String label, String value, {Color? color}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                color: color ?? AppColors.homeTextColor1,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    // The back button must not return to the filled form.
    return PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: const Color(0xFF101725),
        insetPadding: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check_circle_rounded,
                size: 52,
                color: AppColors.greenTextColor,
              ),
              const SizedBox(height: 10),
              Text(
                'রেজিস্ট্রেশন সফলভাবে জমা হয়েছে',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.homeTextColor1,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              approved
                  ? const AuthBanner(
                      'এখনই আপনার ইমেইল বা ফোন ও পাসওয়ার্ড দিয়ে লগইন করুন।',
                      title: 'আপনার অ্যাকাউন্ট সক্রিয় হয়েছে।',
                      tone: AuthTone.success,
                    )
                  : const AuthBanner(
                      'আপনার অ্যাকাউন্টটি বর্তমানে আমাদের অ্যাডমিন টিমের '
                      'পর্যালোচনায় রয়েছে। অ্যাকাউন্ট সক্রিয় হওয়া মাত্রই '
                      'আপনাকে SMS এবং WhatsApp এর মাধ্যমে জানানো হবে।',
                      title: 'ধন্যবাদ!',
                      tone: AuthTone.warning,
                    ),
              row('নাম:', name),
              row('ইমেইল:', email),
              row('ফোন:', phone),
              row(
                'স্ট্যাটাস:',
                approved ? 'সক্রিয়' : 'অ্যাডমিন অনুমোদনের অপেক্ষায়',
                color: approved ? AppColors.greenTextColor : AppColors.golden,
              ),
              const SizedBox(height: 16),
              AuthButton(label: 'লগইন করুন', onTap: onLogin),
              if (!approved) ...[
                const SizedBox(height: 10),
                AuthOutlineButton(
                  label: 'জরুরি অনুমোদনের জন্য WhatsApp',
                  icon: Icons.chat_rounded,
                  color: const Color(0xFF25D366),
                  onTap: () => SiteLinks.openWhatsApp(
                    'Hello ResellerBrain Support Team,'
                    '\nI have just registered as a dropshipper.'
                    '\nName: $name\nEmail: $email\nPhone: $phone'
                    '\nPlease review and activate my account.',
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
