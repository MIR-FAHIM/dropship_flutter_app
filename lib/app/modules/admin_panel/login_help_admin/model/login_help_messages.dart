import '../../wa_template_admin/model/wa_ready_message.dart';
import 'login_help_model.dart';

/// The two messages of Login Help. Keep the texts the same as the web's
/// loginHelpMessages.js.
///
/// The second one is only for dropshippers: only their password can be reset
/// here. [password] is known only right after a reset.
List<WaReadyMessage> loginHelpMessages(
  LoginHelpPerson person, {
  String password = '',
}) {
  final name = person.name.trim().isEmpty ? 'ভাই' : person.name.trim();
  final account = person.email.isEmpty
      ? '📱 ফোন: ${person.phone}'
      : '📧 ইমেইল: ${person.email}';
  return [
    WaReadyMessage(
      title: 'লগইন সাহায্য',
      subtitle: 'লগইন করতে পারছেন না',
      body:
          '''
আসসালামু আলাইকুম $name!

আমরা দেখলাম আপনি ResellerBrain-এ লগইন করার চেষ্টা করেছেন, কিন্তু পাসওয়ার্ড না মেলায় লগইন হয়নি।

আমরা কি আপনাকে সাহায্য করব, নাকি আপনার পাসওয়ার্ড রিসেট করে দেব?

নিজে রিসেট করতে চাইলে এই লিংকে যান:
👉 https://resellerbrain.com/forgot-password

ধন্যবাদ,
Admin, ResellerBrain Team''',
    ),
    if (person.isDropshipper)
      WaReadyMessage(
        title: 'নতুন পাসওয়ার্ড',
        subtitle: 'পাসওয়ার্ড বদলানোর পর',
        password: password,
        body:
            '''
আসসালামু আলাইকুম $name!

আপনার ResellerBrain পাসওয়ার্ড পরিবর্তন করে দেওয়া হয়েছে।

🔗 লগইন: https://resellerbrain.com/login
$account
🔑 পাসওয়ার্ড: $password

লগইন করে পাসওয়ার্ডটি বদলে নিন।

ধন্যবাদ,
Admin, ResellerBrain Team''',
      ),
  ];
}
