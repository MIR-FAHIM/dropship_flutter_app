import '../../../../api_providers/json_api.dart';

typedef TakeCareTask = ({String key, String label, bool done});

/// How far ResellerBrain's team has helped this dropshipper.
class TakeCareCase {
  TakeCareCase.fromJson(Map<String, dynamic> json)
    : stage = '${json['stage'] ?? ''}',
      formSubmitted = json['form_submitted'] == true,
      answers = asMap(json['answers']),
      pageLinks = [
        if (json['facebook_page_links'] case final List links)
          for (final link in links)
            if (link != null && '$link'.isNotEmpty) '$link',
      ],
      siteLink = '${json['ecommerce_link'] ?? ''}',
      stageNote = '${json['stage_note'] ?? ''}'.trim(),
      tasks = [
        for (final task in asRows(json['tasks']))
          (
            key: '${task['key']}',
            label: _taskLabels[task['key']] ?? '${task['label']}',
            done: task['done'] == true,
          ),
      ];

  static const _taskLabels = {
    'take_care_form': 'Take Care ফর্ম পূরণ',
    'create_facebook_page': 'একটি ফেসবুক পেজ খুলুন এবং লিংক দিন',
    'submit_page_links': 'আপনার ফেসবুক পেজের লিংক দিন',
    'submit_ecommerce_link': 'আপনার ওয়েবসাইটের লিংক দিন',
    'install_whatsapp_business': 'WhatsApp Business অ্যাপ ইনস্টল করুন',
  };

  /// The steps in order: stage → name.
  static const journey = {
    'setup': 'সেটআপ',
    'review': 'রিভিউ',
    'initial_working': 'ট্রেনিং',
    'first_order': 'প্রথম অর্ডার',
    'professional': 'প্রফেশনাল',
  };

  static const _messages = {
    'setup': 'নিচের কাজগুলো শেষ করুন — তারপর আমাদের টিম আপনার পেজ রিভিউ করবে।',
    'review':
        'ধন্যবাদ! আমাদের টিম আপনার পেজ ও লিংক দেখছে। শীঘ্রই আপনার সাথে '
        'যোগাযোগ করব।',
    'initial_working':
        'আপনি এখন ট্রেনিং ধাপে আছেন: উইনিং প্রোডাক্ট বেছে নিন, কনটেন্ট পোস্ট '
        'করুন। প্রথম অর্ডার ডেলিভারি হলেই পরের ধাপে যাবেন।',
    'first_order':
        'অভিনন্দন! 🎉 আপনার প্রথম অর্ডার ডেলিভারি হয়েছে। ৫টি সম্পন্ন অর্ডারে '
        'আপনি প্রফেশনাল ড্রপশিপার হবেন।',
    'professional': 'আপনি এখন একজন প্রফেশনাল ড্রপশিপার! 🌳 এভাবেই এগিয়ে যান।',
    'paused':
        'Take Care ফানেলের মাধ্যমে অর্ডার পেতে আপনাকে বিভিন্ন সাপোর্ট ও '
        'প্রায়োরিটি দেওয়া হবে। কোন প্রোডাক্ট চালালে ভালো হবে, ResellerBrain '
        'আগে থেকেই আপনাকে জানিয়ে দেবে — এই সপ্তাহের উইনিং প্রোডাক্টও আপনাকে '
        'জানানো হবে।',
  };

  final String stage;
  final bool formSubmitted;
  final Map<String, dynamic> answers;
  final List<String> pageLinks;
  final String siteLink;

  /// What the team wrote for the setup.
  final String stageNote;
  final List<TakeCareTask> tasks;

  String get message => _messages[stage] ?? '';
  bool get isPaused => stage == 'paused';

  /// Asked again when they left the program.
  bool get needsForm => !formSubmitted || stage == 'dropped';

  bool get showsTasks =>
      tasks.isNotEmpty && (stage == 'setup' || stage == 'review');

  /// Its place in [journey], or -1 (paused).
  int get step => journey.keys.toList().indexOf(stage);
}
