import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../common/bangla.dart';
import '../model/fb_page.dart';
import '../repository/facebook_repository.dart';

/// How the post went on one page.
typedef PostResult = ({
  String page,
  bool ok,
  bool scheduled,
  String url,
  bool reconnect,
  String message,
});

/// Puts a product on their Facebook pages, now or later.
class FacebookPostController extends GetxController {
  FacebookPostController(this._repository, this.root);

  final FacebookRepository _repository;
  final RootDropshipperController root;

  static const maxCaption = 5000;

  int _product = 0;
  Map<String, dynamic> _draft = const {};

  final loading = true.obs;
  final problem = ''.obs;
  final pages = <FbPage>[].obs;
  final images = <String>[].obs;

  final chosenPages = <int>{}.obs;

  /// Places in [images], in the order of the post.
  final chosenPhotos = <int>[].obs;
  final priceField = TextEditingController();
  final captionField = TextEditingController();

  /// They wrote in the text: a new price no longer writes it again.
  final edited = false.obs;
  final later = false.obs;
  final time = DateTime.now().obs;
  final posting = false.obs;
  final results = Rxn<List<PostResult>>();

  num _limit(String name, num other) {
    final value = asNumber(asMap(_draft['limits'])[name]);
    return value > 0 ? value : other;
  }

  int get maxPhotos => _limit('max_photos', 10).toInt();
  Duration get _soonest =>
      Duration(minutes: _limit('min_schedule_minutes', 15).toInt());
  Duration get _latest =>
      Duration(days: _limit('max_schedule_days', 30).toInt());

  DateTime get firstTime => DateTime.now().add(_soonest);
  DateTime get lastTime => DateTime.now().add(_latest);

  @override
  void onClose() {
    priceField.dispose();
    captionField.dispose();
    super.onClose();
  }

  /// Before the page opens.
  void start(int product) {
    _product = product;
    _draft = const {};
    loading.value = true;
    problem.value = '';
    results.value = null;
    posting.value = false;
    unawaited(load());
  }

  Future<void> load() async {
    final product = _product;
    loading.value = true;
    problem.value = '';
    final reply = await _repository.draft(product);
    if (isClosed || product != _product) return;
    loading.value = false;
    if (!reply.ok) {
      problem.value = reply.problem('তথ্য আনা যায়নি। পরে আবার চেষ্টা করুন।');
      return;
    }
    _draft = reply.dataMap;
    pages.value = asRows(_draft['pages']).map(FbPage.fromJson).toList();
    final photos = _draft['images'];
    images.value = [
      if (photos is List)
        for (final url in photos) '$url',
    ];
    chosenPages.assignAll({
      for (final page in pages)
        if (page.connected) page.id,
    });
    chosenPhotos.value = [for (var i = 0; i < images.length && i < 4; i++) i];
    final price = asNumber(asMap(_draft['product'])['suggested_price']);
    priceField.text = price > 0 ? '${price.round()}' : '';
    later.value = false;
    time.value = DateTime.now().add(const Duration(minutes: 60));
    writeAgain();
  }

  /// The ready text, in place of what was typed.
  void writeAgain() {
    captionField.text = _caption;
    edited.value = false;
  }

  String get _caption {
    final product = asMap(_draft['product']);
    final about = '${product['description'] ?? ''}'.trim();
    final short = about.characters.length > 220
        ? '${about.characters.take(220)}…'
        : about;
    final price = typedTaka(priceField.text) ?? 0;
    return [
      '🔥 ${product['name'] ?? ''}',
      if (short.isNotEmpty) '\n✅ $short',
      if (price > 0) '\n💰 দাম: ${banglaTaka(price)}',
      '🚚 সারা বাংলাদেশে ক্যাশ অন ডেলিভারি',
      '\n📩 অর্ডার করতে পেজে ইনবক্স করুন অথবা কমেন্টে "অর্ডার" লিখুন',
    ].join('\n');
  }

  void priceTyped(String _) {
    if (!edited.value) captionField.text = _caption;
  }

  void togglePage(FbPage page) =>
      chosenPages.remove(page.id) ? null : chosenPages.add(page.id);

  void togglePhoto(int index) {
    if (chosenPhotos.remove(index)) return;
    if (chosenPhotos.length >= maxPhotos) {
      showLeadSnack('সর্বোচ্চ ${banglaDigits(maxPhotos)}টি ছবি', warning: true);
      return;
    }
    chosenPhotos.add(index);
  }

  Future<void> publish() async {
    if (posting.value) return;
    final caption = captionField.text.trim();
    final wrong = chosenPages.isEmpty
        ? 'অন্তত একটি পেজ বাছাই করুন'
        : caption.isEmpty
        ? 'ক্যাপশন লিখুন'
        : later.value && time.value.isBefore(firstTime)
        ? 'অন্তত ${banglaDigits(_soonest.inMinutes)} মিনিট পরের সময় দিন'
        : later.value && time.value.isAfter(lastTime)
        ? 'সর্বোচ্চ ${banglaDigits(_latest.inDays)} দিন পরের সময় দেওয়া যায়'
        : '';
    if (wrong.isNotEmpty) {
      showLeadSnack(wrong, error: true);
      return;
    }
    posting.value = true;
    final product = _product;
    final reply = await _repository.publish(product, {
      'page_ids': chosenPages.toList(),
      'caption': caption,
      'image_indexes': chosenPhotos.toList(),
      if (later.value) 'scheduled_at': time.value.toUtc().toIso8601String(),
    });
    if (isClosed) return;
    posting.value = false;
    // A failed post also tells how it went on every page.
    final rows = asRows(reply.dataMap['results']);
    if (reply.ok) {
      final count = chosenPages.length;
      root.tracker.track(
        'facebook.post_publish',
        subjectId: product,
        value:
            '$count page${count > 1 ? 's' : ''}'
            '${later.value ? ', scheduled' : ''}',
      );
    }
    if (reply.ok || rows.isNotEmpty) {
      results.value = [
        for (final row in rows)
          (
            page: '${row['page_name'] ?? ''}',
            ok: row['ok'] == true,
            scheduled: row['status'] == 'scheduled',
            url: '${row['post_url'] ?? ''}',
            reconnect: row['reason'] == 'needs_reconnect',
            message: '${row['message'] ?? ''}',
          ),
      ];
    }
    if (reply.ok) {
      showLeadSnack(reply.message.isEmpty ? 'পোস্ট হয়েছে' : reply.message);
    } else {
      showLeadSnack(
        reply.offline
            // It may be on the page already: a second try would post it twice.
            ? 'উত্তর পাওয়া যায়নি। আবার পোস্ট করার আগে পোস্ট হিস্টোরি দেখুন।'
            : reply.problem('পোস্ট করা যায়নি'),
        error: true,
      );
    }
  }

  void another() => results.value = null;
}
