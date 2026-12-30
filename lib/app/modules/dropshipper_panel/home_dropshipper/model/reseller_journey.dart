import 'package:flutter/material.dart';

import '../../../root/model/dropshipper_menu.dart';

typedef JourneyTask = ({String label, String? hint, String path});

/// A stop on the reseller road. Milestones open at a number of delivered
/// orders; rest stops are always open and hold things to learn and set up.
class JourneyStation {
  const JourneyStation({
    required this.id,
    required this.at,
    required this.short,
    required this.title,
    required this.icon,
    required this.color,
    required this.meaning,
    this.benefits = const [],
    this.tasks = const [],
  });

  final String id;
  final int at;
  final String short;
  final String title;
  final IconData icon;
  final Color color;
  final String meaning;
  final List<String> benefits;
  final List<JourneyTask> tasks;

  bool get rest => tasks.isNotEmpty;
}

const journeyStations = [
  JourneyStation(
    id: 'start',
    at: 0,
    short: 'স্টার্ট',
    title: 'রেজিস্ট্রেশন',
    icon: Icons.rocket_launch_rounded,
    color: Color(0xFF38BDF8),
    meaning:
        'ResellerBrain-এ আপনার যাত্রা শুরু। প্রথম অর্ডার ডেলিভারি করে প্রথম স্টেশনে পৌঁছান।',
    benefits: [
      'স্টক না কিনেই হাজারো পণ্য বিক্রির সুযোগ',
      'পণ্যের ছবি, ভিডিও ও Facebook কনটেন্ট রেডি',
      'নিজের বিক্রয়মূল্য ঠিক করে লাভ রাখার সুযোগ',
    ],
  ),
  JourneyStation(
    id: 'first',
    at: 1,
    short: 'প্রথম অর্ডার',
    title: 'প্রথম সফল ডেলিভারি',
    icon: Icons.auto_awesome_rounded,
    color: Color(0xFF34D399),
    meaning: 'প্রথম অর্ডার সফলভাবে ডেলিভারি হলো। আপনি এখন আসল রিসেলার!',
    benefits: [
      'প্রথম লাভ আপনার ওয়ালেটে যোগ হবে',
      'ওয়ালেট থেকে টাকা উইথড্র করতে পারবেন',
      'সেলস ও প্রফিট ড্যাশবোর্ডে সব হিসাব দেখবেন',
    ],
  ),
  JourneyStation(
    id: 'security',
    at: 5,
    short: 'সিকিউরিটি ফ্রি',
    title: 'অ্যাডভান্স সিকিউরিটি মানি বন্ধ',
    icon: Icons.verified_user_rounded,
    color: Color(0xFF22C55E),
    meaning:
        '৫টি অর্ডার সম্পূর্ণ হলে প্রতি অর্ডারে আর অ্যাডভান্স সিকিউরিটি মানি দিতে হবে না।',
    benefits: [
      'অর্ডারে অ্যাডভান্স সিকিউরিটি মানি লাগবে না',
      'টাকা আটকে না রেখে বেশি অর্ডার নিতে পারবেন',
      'বিশ্বস্ত রিসেলার হিসেবে গণ্য হবেন',
    ],
  ),
  JourneyStation(
    id: 'rest-store',
    at: 5,
    short: 'স্টোর সাজান',
    title: 'রেস্ট ও লার্ন: নিজের স্টোর সাজান',
    icon: Icons.local_cafe_rounded,
    color: Color(0xFF14B8A6),
    meaning:
        'একটু থামুন, এবার নিজের ব্র্যান্ড গুছিয়ে নিন। এগুলো করলে কাস্টমারের আস্থা আর বিক্রি দুটোই বাড়বে।',
    tasks: [
      (
        label: 'আপনার স্টোর প্রোফাইল তৈরি করুন',
        hint: null,
        path: DropshipperPaths.storeProfile,
      ),
      (
        label: 'প্রথম ল্যান্ডিং পেজ বানান',
        hint: 'যেকোনো পণ্যের পেজ থেকে ল্যান্ডিং পেজ তৈরি করা যায়',
        path: DropshipperPaths.products,
      ),
      (
        label: 'Facebook পেজ ResellerBrain-এর সাথে কানেক্ট করুন',
        hint: null,
        path: DropshipperPaths.facebookPages,
      ),
    ],
  ),
  JourneyStation(
    id: 'teammate',
    at: 50,
    short: 'টিমমেট',
    title: 'ResellerBrain Teammate ব্যাজ',
    icon: Icons.verified_rounded,
    color: Color(0xFF60A5FA),
    meaning: '৫০টি সফল ডেলিভারি! আপনি এখন ResellerBrain-এর টিমমেট।',
    benefits: [
      'প্রোফাইলে ResellerBrain Teammate ব্যাজ',
      'ResellerBrain কমিউনিটিতে টিমমেট হিসেবে পরিচিতি',
    ],
  ),
  JourneyStation(
    id: 'rest-team',
    at: 50,
    short: 'টিম গড়ুন',
    title: 'রেস্ট ও লার্ন: নিজের টিম গড়ুন',
    icon: Icons.local_cafe_rounded,
    color: Color(0xFF14B8A6),
    meaning:
        'আপনি এখন অভিজ্ঞ সেলার। অন্যদের রিসেলিং শেখান, নিজের টিম গড়ুন আর টিমের বিক্রি থেকে প্যাসিভ ইনকাম করুন।',
    tasks: [
      (
        label: 'সেলার কোড শেয়ার করে রিসেলিং টিম গড়ুন',
        hint: 'আপনার সেলার কোড প্রোফাইল ও My Team পেজে আছে',
        path: DropshipperPaths.myTeam,
      ),
      (
        label: 'প্যাসিভ ইনকাম কীভাবে কাজ করে জানুন',
        hint: null,
        path: DropshipperPaths.passiveIncome,
      ),
    ],
  ),
  JourneyStation(
    id: 'vip',
    at: 100,
    short: 'VIP',
    title: 'VIP ব্যাজ',
    icon: Icons.workspace_premium_rounded,
    color: Color(0xFFFBBF24),
    meaning: '১০০টি সফল ডেলিভারিতে আপনি VIP রিসেলার!',
    benefits: ['প্রোফাইলে VIP ব্যাজ', 'সফল সেলার হিসেবে বিশেষ পরিচিতি'],
  ),
  JourneyStation(
    id: 'partner',
    at: 500,
    short: 'পার্টনার',
    title: 'প্রাথমিক পার্টনারশিপ',
    icon: Icons.handshake_rounded,
    color: Color(0xFFF97316),
    meaning: 'ResellerBrain-এর সাথে প্রাথমিক পার্টনারশিপ শুরু।',
    benefits: [
      'ResellerBrain-এর সাথে প্রাথমিক পার্টনারশিপ',
      'পার্টনারশিপের বিস্তারিত নিয়ে আমাদের টিম যোগাযোগ করবে',
    ],
  ),
  JourneyStation(
    id: 'vip-panel',
    at: 1000,
    short: 'VIP প্যানেল',
    title: 'VIP প্যানেল ও ডেডিকেটেড সাপোর্ট',
    icon: Icons.headset_mic_rounded,
    color: Color(0xFFE879F9),
    meaning:
        'বড় সেলারের জন্য বড় সুবিধা: আলাদা প্যানেল আর নিজস্ব সাপোর্ট টিম।',
    benefits: [
      'VIP অর্ডার ম্যানেজমেন্টের জন্য আলাদা প্যানেল',
      'আপনার জন্য ডেডিকেটেড সাপোর্ট টিম',
    ],
  ),
  JourneyStation(
    id: 'nepal',
    at: 3000,
    short: 'নেপাল ট্যুর',
    title: 'নেপাল আন্তর্জাতিক ট্যুর',
    icon: Icons.landscape_rounded,
    color: Color(0xFFA78BFA),
    meaning: '৩,০০০টি সফল ডেলিভারিতে হিমালয় আপনার অপেক্ষায়!',
    benefits: [
      'ResellerBrain-এর পক্ষ থেকে নেপাল আন্তর্জাতিক ট্যুর প্যাকেজ',
      'ট্যুরের তারিখ ও বিস্তারিত আমাদের টিম জানাবে',
    ],
  ),
  JourneyStation(
    id: 'written',
    at: 5000,
    short: 'লিখিত পার্টনার',
    title: 'লিখিত পার্টনারশিপ',
    icon: Icons.history_edu_rounded,
    color: Color(0xFFFACC15),
    meaning: 'জার্নির শেষ স্টেশন। আপনি এখন ResellerBrain-এর অংশীদার।',
    benefits: [
      'ResellerBrain-এর সাথে লিখিত পার্টনারশিপ চুক্তি',
      'আনুষ্ঠানিকভাবে ResellerBrain-এর অংশীদার',
    ],
  ),
];

enum StationState { done, next, locked, rest }

/// Where a dropshipper with [delivered] orders is on the road.
class JourneyProgress {
  factory JourneyProgress(int delivered) {
    const stations = journeyStations;
    // Rest stops count as passed once their milestone is reached.
    var position = 0;
    for (var i = 0; i < stations.length; i++) {
      if (delivered >= stations[i].at) position = i;
    }
    final last = stations.length - 1;
    final next = position < last ? position + 1 : null;
    final fraction = next == null
        ? 0.0
        : ((delivered - stations[position].at) /
                  (stations[next].at - stations[position].at))
              .clamp(0.0, 1.0);
    final reached = milestones.where((s) => delivered >= s.at).toList();
    return JourneyProgress._(
      delivered: delivered,
      position: position,
      next: next,
      fraction: fraction,
      done: reached.length,
      current: reached.isEmpty ? stations.first : reached.last,
    );
  }

  const JourneyProgress._({
    required this.delivered,
    required this.position,
    required this.next,
    required this.fraction,
    required this.done,
    required this.current,
  });

  static final milestones = journeyStations
      .where((s) => !s.rest && s.at > 0)
      .toList(growable: false);

  final int delivered;

  /// The last station passed, and the one after it.
  final int position;
  final int? next;

  /// 0..1 between the two.
  final double fraction;

  /// Milestones reached, and the latest of them.
  final int done;
  final JourneyStation current;

  /// 0..1 of the whole road.
  double get total => (position + fraction) / (journeyStations.length - 1);

  int get left => next == null ? 0 : journeyStations[next!].at - delivered;

  /// The rest stop they are at, otherwise the next station.
  int get suggested =>
      journeyStations[position].rest ? position : next ?? position;

  StationState stateOf(int index) => journeyStations[index].rest
      ? StationState.rest
      : index <= position
      ? StationState.done
      : index == next
      ? StationState.next
      : StationState.locked;

  /// 0..1 towards a milestone, from the milestone before it.
  double towards(int index) {
    final before = journeyStations
        .take(index)
        .lastWhere((s) => !s.rest, orElse: () => journeyStations.first);
    final distance = journeyStations[index].at - before.at;
    return ((delivered - before.at) / (distance == 0 ? 1 : distance)).clamp(
      0.0,
      1.0,
    );
  }
}
