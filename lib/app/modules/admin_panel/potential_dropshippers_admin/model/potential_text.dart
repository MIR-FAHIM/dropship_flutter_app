import 'potential_person.dart';

/// Words and small rules of the page, the same as the web's `potentialText.js`.

/// The way to a campaign or professional marketing: key, label, help.
const potentialStages = [
  ('new', 'To invite', 'Nothing sent yet'),
  ('invited', 'Invited', 'Waiting for their answer'),
  ('agreed', 'Ready to start', 'Said yes or asked for an expert'),
  ('running', 'Running', 'Ads on or expert working'),
];

const potentialTracks = {
  'campaign': 'Campaign',
  'marketing': 'Professional marketing',
};

const potentialLevels = {'hot': 'Hot', 'warm': 'Warm', 'low': 'Quiet now'};

const potentialStatuses = {
  'new': 'New',
  'contacted': 'Contacted',
  'follow_up': 'Follow up',
  'ordered': 'Ordered',
  'not_interested': 'Not interested',
  'hidden': 'Hidden (test account)',
};

/// What they did.
const potentialGroups = {
  'said_yes': 'Said yes or asked for help',
  'almost_ordered': 'Opened Quick Order, did not order',
  'never_ordered': 'Never ordered',
  'looking_again': 'Ordered before, looking again',
  'active_seller': 'Active sellers',
};

const _todo = {
  'said_yes': 'Help them start the ad',
  'almost_ordered': 'Ask what stopped them, then invite',
  'never_ordered': 'Invite with a product they open often',
  'looking_again': 'Invite with a new product',
  'active_seller': 'Already selling: invite to pro marketing to sell more',
};

const _answers = {
  'run': 'Will run ads',
  'help': 'Needs help',
  'running': 'Ad is running',
  'no': 'Not interested',
};

const _hire = {
  'requested': 'Asked for an expert',
  'contacted': 'Expert request in progress',
  'active': 'Expert is working',
  'completed': 'Expert job completed',
};

String campaignAnswerText(CampaignProduct product) =>
    _answers[product.answer] ?? 'No answer yet';

String hireText(HireRequest hire) => _hire[hire.status] ?? hire.status;

/// "Campaign: Invited", or only "To invite" while nothing was sent.
String stageText(PotentialPerson p) => [
  potentialTracks[p.track],
  for (final (key, label, _) in potentialStages)
    if (key == p.stage) label,
].nonNulls.join(': ');

/// What the admin does next with this person.
String nextStep(PotentialPerson p) => switch (p.stage) {
  'running' => 'Follow the results',
  'agreed' when p.track == 'marketing' => 'Give the request to an expert',
  'agreed' when p.recommended.any((r) => r.answer == 'help') =>
    'Needs help: start the ad together, or invite to pro marketing',
  'agreed' => 'Help them start the ad',
  'invited' => 'Ask for their answer on WhatsApp',
  _ => _todo[p.group] ?? '',
};

String _times(String n) => '$n ${n == '1' ? 'time' : 'times'}';

String reasonText(PotentialReason r) => switch (r.key) {
  'answered' => 'Said: ${_answers[r.value] ?? r.value}',
  'quick_order' => 'Opened Quick Order ${_times(r.value)}, no order',
  'days_back' => 'Opened products on ${r.value} days',
  'opens' => 'Opened products ${_times(r.value)}',
  'material' => 'Took photos, text or video ${_times(r.value)}',
  'landing_page' => 'Made a landing page',
  'take_care' => 'Sent the Take Care form',
  'ordered_before' => 'Ordered before (${r.value})',
  _ => r.key,
};

/// Why this product can't be picked for an invitation; null when it can.
String? campaignBlock(PotentialPerson person, PotentialProduct product) {
  if (person.recommended.any((r) => r.productId == product.id)) {
    return 'Already in this campaign';
  }
  return product.isOrderable ? null : 'Cannot be ordered now';
}

/// The ready text of the professional marketing invitation.
String marketingMessage(String name) =>
    '${name.isEmpty ? '' : '$name, '}আপনার প্রোডাক্টের বিজ্ঞাপন চালাতে আমাদের ভেরিফাইড মার্কেটিং এক্সপার্ট সাহায্য করতে পারেন। Hire Experts পেজ থেকে এক্সপার্ট দেখে রিকোয়েস্ট পাঠান।';

/// The chosen filters. An empty value means "all".
class PotentialFilter {
  const PotentialFilter({
    this.stage = '',
    this.level = '',
    this.status = '',
    this.track = '',
    this.group = '',
  });

  final String stage;
  final String level;
  final String status;
  final String track;
  final String group;

  bool get isEmpty => '$stage$level$status$track$group'.isEmpty;

  PotentialFilter copyWith({
    String? stage,
    String? level,
    String? status,
    String? track,
    String? group,
  }) => PotentialFilter(
    stage: stage ?? this.stage,
    level: level ?? this.level,
    status: status ?? this.status,
    track: track ?? this.track,
    group: group ?? this.group,
  );

  bool matches(PotentialPerson p, [String search = '']) {
    bool ok(String wanted, String value) => wanted.isEmpty || wanted == value;
    final words = search.trim().toLowerCase();
    return (status.isEmpty ? !p.isPutAway : p.status == status) &&
        ok(stage, p.stage) &&
        ok(level, p.level) &&
        ok(track, p.track) &&
        ok(group, p.group) &&
        (words.isEmpty ||
            '${p.name} ${p.phone} ${p.id}'.toLowerCase().contains(words));
  }
}
