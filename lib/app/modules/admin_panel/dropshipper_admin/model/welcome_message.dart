import '../../wa_template_admin/model/wa_ready_message.dart';

/// The WhatsApp message a dropshipper gets when their account is activated.
const welcomeMessage = WaReadyMessage(
  title: '✅ অ্যাকাউন্ট Active হয়েছে',
  subtitle: 'এখন Welcome মেসেজটি পাঠান',
  body: _welcomeBody,
);

/// The same message, sent again later from the profile.
const welcomeAgainMessage = WaReadyMessage(
  title: 'Welcome মেসেজ',
  subtitle: 'লগইন, ভিডিও ও Community লিংক',
  body: _welcomeBody,
);

const _welcomeBody = '''
🎉 *Welcome to ResellerBrain!* 🎉

আসসালামু আলাইকুম,

আপনার Dropshipper অ্যাকাউন্টটি সফলভাবে Active করা হয়েছে। ✅

*🚀 ResellerBrain দিয়ে যা যা করতে পারবেন:*

✅ যেকোনো পণ্যের ছবি, ভিডিও ও বিস্তারিত সংগ্রহ করে নিজের প্ল্যাটফর্মে নিজের নির্ধারিত দামে বিক্রি করতে পারবেন।

🤖 Claude AI যুক্ত করে ব্যবসার বিভিন্ন কাজে AI-এর সহায়তা নিতে পারবেন।

🔥 আপনার ব্যবসার অগ্রগতি ও বিশ্লেষণের ভিত্তিতে সময়ে সময়ে Winning Product Suggestion পাবেন।

📢 প্রয়োজনে আমাদের কাছ থেকে Content Posting ও Boosting Support নিতে পারবেন।

🌐 যেকোনো পণ্যের জন্য তৈরি Landing Page ও Website পাবেন।

*📌 কাজ শুরু করার আগে এই ৩টি গুরুত্বপূর্ণ লিংক দেখে নিন:*

*1️⃣ আপনার প্যানেল লগইন লিংক:*
👉 https://resellerbrain.com/login

*2️⃣ প্রথম দিন থেকেই অর্ডার পেতে ভিডিওটি দেখুন:*
🎥 https://youtu.be/sfCFK8KUT0c

*3️⃣ আমাদের Official WhatsApp Community-তে যুক্ত হোন:*
👥 https://chat.whatsapp.com/LklPkEQYEJr4n3WeLmh0bX

এখানে পাবেন নতুন প্রোডাক্ট আপডেট, গুরুত্বপূর্ণ তথ্য ও প্রয়োজনীয় সাপোর্ট।

যেকোনো প্রয়োজনে আমরা আপনার পাশে আছি। 🤝

শুভ হোক আপনার রিসেলিং যাত্রা!

*Team ResellerBrain*''';
