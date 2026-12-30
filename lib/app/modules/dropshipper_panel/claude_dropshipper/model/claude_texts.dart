import 'package:flutter/material.dart';

/// The guide of the website's Claude AI page.
class ClaudeTexts {
  /// Screens of the Claude app (Android), steps 2 to 8. [width] and [height]
  /// keep the place while the picture loads.
  static const phone =
      <({String shot, double width, double height, String title, String text})>[
        (
          shot: 'menu',
          width: 522,
          height: 250,
          title: 'Claude অ্যাপে সেটিংস খুলুন',
          text: 'বাঁ দিকের মেনু খুলে নিচের গিয়ার আইকনে চাপুন।',
        ),
        (
          shot: 'connectors',
          width: 600,
          height: 935,
          title: 'Connectors-এ যান',
          text: 'তালিকা থেকে Connectors চাপুন।',
        ),
        (
          shot: 'add',
          width: 600,
          height: 335,
          title: 'নতুন connector যোগ করুন',
          text: 'উপরের + চেপে Add custom connector বাছাই করুন।',
        ),
        (
          shot: 'address',
          width: 600,
          height: 945,
          title: 'ঠিকানাটি পেস্ট করুন',
          text: 'Server URL ঘরে কপি করা ঠিকানাটি পেস্ট করে Continue চাপুন।',
        ),
        (
          shot: 'confirm',
          width: 600,
          height: 1105,
          title: 'Add চাপুন',
          text:
              'কিছু বদলাবেন না, শুধু নিচের Add চাপুন। হলুদ লেখা দেখালেও সমস্যা নেই।',
        ),
        (
          shot: 'login',
          width: 600,
          height: 1225,
          title: 'ResellerBrain-এ লগইন করুন',
          text:
              'আপনার ResellerBrain-এর মোবাইল নম্বর ও পাসওয়ার্ড দিয়ে "লগইন করে অনুমতি '
              'দিন" চাপুন। এই পেজ নিজে না এলে তালিকার ResellerBrain-এ চেপে Connect '
              'দিন।',
        ),
        (
          shot: 'done',
          width: 600,
          height: 900,
          title: 'হয়ে গেছে!',
          text:
              'Connectors তালিকায় ResellerBrain দেখাবে। এবার নতুন চ্যাটে প্রশ্ন করুন।',
        ),
      ];

  static const questions = [
    (
      Icons.search_rounded,
      'ResellerBrain-এ ৫০০ টাকার মধ্যে কিচেনের পণ্য দেখাও',
    ),
    (
      Icons.inventory_2_outlined,
      'ResellerBrain-এ আমার শেষ ১০টি অর্ডার ও তাদের অবস্থা দেখাও',
    ),
    (
      Icons.local_shipping_outlined,
      'ResellerBrain-এ আমার কোন অর্ডারগুলো এখন ডেলিভারির পথে আছে?',
    ),
    (
      Icons.account_balance_wallet_outlined,
      'ResellerBrain-এ আমার ব্যালেন্স কত? এখন কত টাকা তুলতে পারব?',
    ),
    (
      Icons.bar_chart_rounded,
      'ResellerBrain-এ আমার ডেলিভারি হওয়া অর্ডারগুলোতে কত লাভ হয়েছে?',
    ),
    (
      Icons.edit_outlined,
      'ResellerBrain থেকে একটি নতুন পণ্য বেছে আমার জন্য ফেসবুক পোস্ট লিখে দাও',
    ),
    (
      Icons.public_rounded,
      'ResellerBrain-এর সাথে আমার নিজের ওয়েবসাইট কীভাবে কানেক্ট করব? সহজ করে বোঝাও',
    ),
    (
      Icons.help_outline_rounded,
      'আমার ওয়েবসাইট কি ResellerBrain-এর সাথে ঠিকমতো কানেক্ট আছে?',
    ),
  ];

  static const notes = [
    'আপনার নিজের Claude অ্যাকাউন্ট লাগবে। ফ্রি অ্যাকাউন্টেও চলে, তবে ব্যবহারের সীমা '
        'আছে এবং একটির বেশি custom connector যোগ করা যায় না।',
    'ছবিগুলো Android অ্যাপের। আপনার ফোনে বা অ্যাপের নতুন ভার্সনে দেখতে একটু আলাদা '
        'হতে পারে।',
    'Claude শুধু দেখতে পারে। অর্ডার দিতে, টাকা তুলতে বা কিছু বদলাতে পারে না।',
    'আপনার অর্ডারের কাস্টমারের নাম ও জেলা Claude দেখতে পায়, ফোন নম্বর ও ঠিকানা নয়।',
    'পাসওয়ার্ড বদলালে সংযোগ বন্ধ হয়ে যাবে, আবার যুক্ত করতে হবে।',
  ];
}
