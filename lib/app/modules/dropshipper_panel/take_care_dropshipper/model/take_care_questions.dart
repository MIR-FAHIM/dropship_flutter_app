import '../../common/bangla.dart';

/// The Take Care form: questions, choices and rules. The values match
/// NursingService on the API.
class TakeCareQuestions {
  static const steps = ['আপনার সম্পর্কে', 'আপনার চ্যানেল', 'আপনার দক্ষতা'];

  static const yesNo = {
    'has_facebook_page': 'আপনার কি ফেসবুক পেজ আছে?',
    'whatsapp_business': 'আপনার ফোনে কি WhatsApp Business অ্যাপ আছে?',
    'instagram': 'আপনার কি Instagram আছে?',
    'linkedin': 'আপনার কি LinkedIn আছে?',
    'has_ecommerce': 'আপনার কি কোনো ই-কমার্স ওয়েবসাইট আছে?',
    'understands_dropshipping': 'ড্রপশিপিং কীভাবে কাজ করে আপনি কি বোঝেন?',
    'sold_on_facebook':
        'আগে কখনো ফেসবুক পেজ থেকে কিছু বিক্রি করার চেষ্টা করেছেন?',
    'sales_experience': 'বিক্রি বা সেলসের কোনো অভিজ্ঞতা আছে?',
    'uses_ai': 'AI দিয়ে ছবি বা ভিডিও বানাতে পারেন?',
    'can_talk_to_customers':
        'অর্ডার পেলে কাস্টমারের সাথে ফোনে কথা বলতে পারবেন?',
    'tried_reseller_platform': 'আগে কোনো রিসেল প্ল্যাটফর্মে কাজ করেছেন?',
  };

  /// Questions of the second and third step; the page and the website have
  /// more to fill in below them.
  static const channels = [
    'has_facebook_page',
    'whatsapp_business',
    'instagram',
    'linkedin',
    'has_ecommerce',
  ];
  static const skills = [
    'understands_dropshipping',
    'sold_on_facebook',
    'sales_experience',
    'uses_ai',
    'can_talk_to_customers',
    'tried_reseller_platform',
  ];

  static const choices = {
    'age_range': {
      '18_24': '18–24',
      '25_34': '25–34',
      '35_44': '35–44',
      '45_plus': '45+',
    },
    'gender': {
      'male': 'পুরুষ (Male)',
      'female': 'মহিলা (Female)',
      'other': 'অন্যান্য (Other)',
      'prefer_not': 'বলতে চাই না',
    },
    'time_available': {
      'lt_1h': 'দিনে ১ ঘণ্টার কম',
      '1_2h': 'দিনে ১–২ ঘণ্টা',
      '2_4h': 'দিনে ২–৪ ঘণ্টা',
      'full_time': 'ফুল টাইম',
    },
  };

  static const texts = [
    'facebook_page_count',
    'ecommerce_link',
    'interest_categories',
    'best_call_time',
  ];

  static const links = 'facebook_page_links';
  static const maxLinks = 10;

  static int? _pages(Map<String, Object?> a) {
    final count = int.tryParse(
      latinDigits('${a['facebook_page_count'] ?? ''}').trim(),
    );
    return count != null && count >= 1 && count <= 100 ? count : null;
  }

  /// What is still missing in [step], or empty.
  static String problem(int step, Map<String, Object?> a) {
    if (step == 0) {
      if (a['age_range'] == null) return 'আপনার বয়স নির্বাচন করুন।';
      if (a['time_available'] == null) {
        return 'প্রথম সেলের জন্য কতটা সময় দিতে পারবেন, নির্বাচন করুন।';
      }
      if (a['sales_rating'] == null) {
        return 'আপনার সেলস অভিজ্ঞতাকে ১–৫ রেটিং দিন।';
      }
      return '';
    }
    if ((step == 1 ? channels : skills).any((key) => a[key] == null)) {
      return 'সব প্রশ্নের উত্তর দিন।';
    }
    if (step == 1 && a['has_facebook_page'] == true && _pages(a) == null) {
      return 'কয়টি ফেসবুক পেজ আছে লিখুন (১–১০০)।';
    }
    return '';
  }

  /// The answers as the API takes them.
  static Map<String, dynamic> payload(Map<String, Object?> a) {
    String text(String key) => '${a[key] ?? ''}'.trim();
    final hasPage = a['has_facebook_page'] == true;
    return {
      for (final key in yesNo.keys) key: a[key],
      for (final key in choices.keys) key: a[key],
      'sales_rating': a['sales_rating'],
      'facebook_page_count': hasPage ? _pages(a) : null,
      links: hasPage ? cleanLinks(a[links]) : <String>[],
      'ecommerce_link': a['has_ecommerce'] == true
          ? text('ecommerce_link')
          : '',
      'interest_categories': text('interest_categories'),
      'best_call_time': text('best_call_time'),
    };
  }

  static List<String> cleanLinks(Object? value) => [
    if (value is List)
      for (final link in value)
        if ('$link'.trim().isNotEmpty) '$link'.trim(),
  ];

  /// Only answers of the kind the form uses: a damaged or older draft must
  /// never break the page.
  static Map<String, Object?> usable(Map<String, dynamic> saved) => {
    for (final key in yesNo.keys)
      if (saved[key] is bool) key: saved[key],
    for (final MapEntry(:key, :value) in choices.entries)
      if (value.containsKey(saved[key])) key: saved[key],
    if (asNumber(saved['sales_rating']) case final rating
        when rating >= 1 && rating <= 5)
      'sales_rating': rating.toInt(),
    for (final key in texts)
      if (saved[key] is String || saved[key] is num) key: '${saved[key]}',
    if (saved[links] is List) links: cleanLinks(saved[links]),
  };
}
