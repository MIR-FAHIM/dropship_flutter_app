import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../../api_providers/json_api.dart';
import '../../../../services/auth_service.dart';
import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/bangla.dart';
import '../model/campaign_product.dart';
import '../model/reseller_journey.dart';
import '../repository/home_dropshipper_repository.dart';

typedef TakeCareCard = ({String title, String note, String path});

/// The dropshipper homepage. Every block loads on its own, so one that fails
/// never hides the others.
class HomeDropshipperController extends GetxController {
  HomeDropshipperController(this._repository, this.root);

  final HomeDropshipperRepository _repository;
  final RootDropshipperController root;
  final _storage = GetStorage();

  int? get _userId => Get.find<AuthService>().currentUser.value.id;

  final search = ''.obs;
  final searchField = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    unawaited(loadAll());
  }

  @override
  void onClose() {
    searchField.dispose();
    super.onClose();
  }

  Future<void> loadAll() => Future.wait([
    loadCampaign(),
    loadTakeCare(),
    loadNotices(),
    loadLeaderboard(),
    loadJourney(),
  ]);

  /// Pull to refresh: also the balance, cart and bell in the frame.
  @override
  Future<void> refresh() =>
      Future.wait([loadAll(), root.refreshFrame(), root.loadAccount()]);

  /// Opens a page from a homepage button; [name] goes to the activity report.
  void shortcut(String path, String name) {
    root.tracker.track('home.shortcut', value: name);
    root.open(path);
  }

  /* ---------------------------------------------------------- campaign */

  final campaign = <CampaignProduct>[].obs;

  /// Their own last 30 days, or empty.
  final activity = <String, dynamic>{}.obs;
  final showAllCampaign = false.obs;
  final answering = false.obs;

  /// Campaign rows whose photos were opened on this phone.
  final contentOpened = <int>{}.obs;
  final _seenSent = <int>{};

  static String _contentKey(int id) => 'campaign_content_$id';

  Future<void> loadCampaign() async {
    final reply = await _repository.campaignProducts();
    if (isClosed || !reply.ok) return;
    final items = asRows(reply.data).map(CampaignProduct.fromJson).toList();
    contentOpened.addAll([
      for (final item in items)
        if (_storage.read<bool>(_contentKey(item.id)) == true) item.id,
    ]);
    activity.value = asMap(reply.body['activity']);
    campaign.value = items;
  }

  /// Tells the team once that the product was really on the screen.
  void markSeen(CampaignProduct item) {
    if (item.seen || !_seenSent.add(item.id)) return;
    unawaited(_repository.answerCampaign(item.id, 'seen'));
  }

  void openCampaignProduct(CampaignProduct item, {bool content = false}) {
    if (content) {
      contentOpened.add(item.id);
      unawaited(_storage.write(_contentKey(item.id), true));
    }
    root.tracker.track('campaign.open', subjectId: item.productId);
    root.open(DropshipperPaths.product(item.productId));
  }

  static const _thanks = {
    'run': 'ধন্যবাদ! ছবি ও ক্যাপশন নিয়ে অ্যাড শুরু করুন।',
    'help': 'আমাদের টিমকে জানানো হয়েছে।',
    'running': 'দারুণ! আপনার অর্ডার আমরা দেখছি।',
    'no': 'ঠিক আছে, এটি আর দেখানো হবে না।',
  };

  Future<void> answerCampaign(CampaignProduct item, String answer) async {
    if (answering.value) return;
    answering.value = true;
    final reply = await _repository.answerCampaign(item.id, answer);
    if (isClosed) return;
    answering.value = false;
    if (!reply.ok) {
      showLeadSnack(
        reply.status == 404
            ? 'এই প্রোডাক্টটি আর তালিকায় নেই। পেজটি আবার খুলুন।'
            : 'সেভ হয়নি। আবার চেষ্টা করুন।',
        error: true,
      );
      return;
    }
    root.tracker.track(
      'campaign.answer',
      subjectId: item.productId,
      value: answer,
    );
    showLeadSnack(_thanks[answer] ?? 'Saved');
    await loadCampaign();
  }

  /* --------------------------------------------------------- take care */

  final takeCare = Rxn<TakeCareCard>();

  static const _stages = {
    'setup': 'সেটআপ',
    'review': 'রিভিউ',
    'initial_working': 'ট্রেনিং',
    'first_order': 'প্রথম অর্ডার',
  };
  static const _tasks = {
    'take_care_form': 'Take Care ফর্ম পূরণ করুন',
    'create_facebook_page': 'একটি ফেসবুক পেজ খুলে লিংক দিন',
    'submit_page_links': 'ফেসবুক পেজের লিংক দিন',
    'submit_ecommerce_link': 'ওয়েবসাইটের লিংক দিন',
    'install_whatsapp_business': 'WhatsApp Business ইনস্টল করুন',
  };

  Future<void> loadTakeCare() async {
    final userId = _userId;
    if (userId == null) return;
    final (care, advance) = await (
      _repository.takeCare(),
      _repository.advanceRequirement(userId),
    ).wait;
    if (isClosed || !care.ok) return;
    takeCare.value = takeCareCard(
      care.dataMap['case'] is Map ? asMap(care.dataMap['case']) : null,
      asNumber(advance.dataMap['completed_orders_count']).toInt(),
    );
  }

  /// Their progress, or an invite while they have under 5 completed orders.
  static TakeCareCard? takeCareCard(Map<String, dynamic>? state, int orders) {
    if (state == null
        ? orders >= 5
        : const [
            'professional',
            'dropped',
            'paused',
          ].contains(state['stage'])) {
      return null;
    }
    if (state == null || state['form_submitted'] != true) {
      return (
        title: 'প্রথম সেল করতে সাহায্য চান? — Take Care',
        note:
            '২ মিনিটের ফর্মটি পূরণ করুন, আমাদের টিম আপনাকে হাতে-কলমে '
            'সাহায্য করবে।',
        path: DropshipperPaths.takeCare,
      );
    }
    final stage = '${state['stage']}';
    final title = 'Take Care · আপনি এখন "${_stages[stage] ?? stage}" ধাপে';
    for (final task in asRows(state['tasks'])) {
      if (task['done'] == true) continue;
      return (
        title: title,
        note: 'পরের কাজ: ${_tasks[task['key']] ?? task['label']}',
        path: DropshipperPaths.takeCare,
      );
    }
    // Nothing left to fill in: the sales guideline, to start selling.
    return (
      title: title,
      note: 'বিক্রি শুরু করতে সেলস গাইডলাইন দেখুন',
      path: DropshipperPaths.guideline,
    );
  }

  /* ----------------------------------------------------------- notices */

  final notices = <Map<String, dynamic>>[].obs;
  final noticesLoading = true.obs;
  final noticesFailed = false.obs;

  Future<void> loadNotices() async {
    noticesLoading.value = true;
    final reply = await _repository.notices();
    if (isClosed) return;
    noticesLoading.value = false;
    noticesFailed.value = !reply.ok;
    if (reply.ok) notices.value = asRows(reply.data).take(3).toList();
  }

  /* ------------------------------------------------------- leaderboard */

  static const periods = {
    'week': 'Last 7 Days',
    'month': 'This Month',
    'all': 'All Time',
  };
  final period = 'week'.obs;
  final leaderboard = <Map<String, dynamic>>[].obs;
  final leaderboardLoading = true.obs;
  final leaderboardFailed = false.obs;

  /// Bangladesh days, wherever the phone is.
  static Map<String, String> leaderboardRange(String period, {DateTime? now}) {
    if (period == 'all') return const {};
    final dhaka = (now ?? DateTime.now()).toUtc().add(const Duration(hours: 6));
    final today = DateTime.utc(dhaka.year, dhaka.month, dhaka.day);
    final start = switch (period) {
      'today' => today,
      'month' => DateTime.utc(today.year, today.month),
      _ => today.subtract(const Duration(days: 6)),
    };
    String day(DateTime date) => date.toIso8601String().substring(0, 10);
    return {'start_date': day(start), 'end_date': day(today)};
  }

  void choosePeriod(String value) {
    if (value == period.value) return;
    period.value = value;
    unawaited(loadLeaderboard());
  }

  Future<void> loadLeaderboard() async {
    final wanted = period.value;
    leaderboardLoading.value = true;
    final reply = await _repository.leaderboard(leaderboardRange(wanted));
    if (isClosed || wanted != period.value) return;
    leaderboardLoading.value = false;
    leaderboardFailed.value = !reply.ok;
    if (reply.ok) {
      leaderboard.value = asRows(reply.dataMap['leaderboard']).take(5).toList();
    }
  }

  /* ----------------------------------------------------------- journey */

  final delivered = 0.obs;
  final journeyLoading = true.obs;
  final journeyFailed = false.obs;

  /// The station tapped, or null for the suggested one.
  final station = RxnInt();

  /// A milestone reached since the last visit, celebrated once.
  final newStation = Rxn<JourneyStation>();

  JourneyProgress get progress => JourneyProgress(delivered.value);

  Future<void> loadJourney() async {
    final userId = _userId;
    final reply = await _repository.sellerTeam();
    if (isClosed) return;
    journeyLoading.value = false;
    journeyFailed.value = !reply.ok;
    if (!reply.ok) return;
    delivered.value = asNumber(reply.dataMap['delivered_orders']).toInt();

    final key = 'journey_seen_milestones_$userId';
    final seen = _storage.read<int>(key);
    final now = progress;
    if (seen != null && now.done > seen) newStation.value = now.current;
    unawaited(_storage.write(key, now.done));
  }
}
