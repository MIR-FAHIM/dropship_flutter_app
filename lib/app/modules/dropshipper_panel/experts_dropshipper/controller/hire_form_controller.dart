import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../../api_providers/json_api.dart';
import '../../../../services/auth_service.dart';
import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../common/bangla.dart';
import '../model/ad_expert.dart';
import '../repository/experts_repository.dart';
import 'experts_controller.dart';

/// One expert or service, and the request to hire them. An ad expert gets the
/// full form in three small parts, any other service a short one.
class HireFormController extends GetxController {
  HireFormController(this._repository, this.list);

  final ExpertsRepository _repository;
  final ExpertsController list;
  final _storage = GetStorage();

  static const parts = ['আপনার পেজ', 'প্রোডাক্ট', 'বাজেট'];
  static const times = [
    'যেকোনো সময়',
    'সকাল (১০টা – ১টা)',
    'বিকাল (২টা – ৬টা)',
    'সন্ধ্যা (৬টা – ৯টা)',
  ];
  static const _draftAge = Duration(days: 30);

  /// Where the field of a server error is.
  static const _fields = [
    {'campaign', 'platform', 'page_link', 'website_url'},
    {'category', 'product_id', 'sourcing_id', 'video', 'video_link'},
    {
      'daily_budget_usd', 'days', 'experience', 'experience_note', //
      'brief', 'budget_note', 'preferred_time',
    },
  ];

  ExpertService? service;
  final expert = Rxn<AdExpert>();

  /// The details with screenshots are not here yet.
  final loadingExpert = false.obs;
  final expertProblem = ''.obs;

  /// The request that is open already; 0 when it was sent but its number is
  /// not known, null when there is none.
  final sent = RxnInt();

  /// The form is open.
  final asking = false.obs;
  final part = 0.obs;
  final scroll = ScrollController();

  /// Texts, by the name the API knows them.
  final texts = {
    for (final key in const [
      'page_link', 'website_url', 'video_link', 'daily_budget_usd', //
      'days', 'experience_note', 'brief', 'budget_note',
    ])
      key: TextEditingController(),
  };

  /// Choices, by the name the API knows them.
  final picked = <String, String>{}.obs;
  final product = Rxn<AdProduct>();

  /// "My product is not in the list".
  final fromSourcing = false.obs;
  final errors = <String, String>{}.obs;
  final sending = false.obs;

  final productField = TextEditingController();
  final products = <AdProduct>[].obs;
  final searching = false.obs;
  final productsProblem = ''.obs;
  Timer? _typing;
  int _search = 0;

  /// Open sourcing requests: id → product name.
  final sourcing = <String, String>{}.obs;

  /// Goes up with every page that opens: late answers to an old one are dropped.
  int _visit = 0;
  Timer? _justMoved;

  bool get isLast => expert.value == null || part.value == parts.length - 1;

  String get _draftKey {
    final user = Get.find<AuthService>().currentUser.value.id;
    final target = expert.value == null
        ? 's${service!.id}'
        : 'e${expert.value!.id}';
    return 'hire_draft_${user}_$target';
  }

  num number(String key) => num.tryParse(latinDigits(texts[key]!.text)) ?? 0;

  HireEstimate? get estimate =>
      expert.value?.price?.estimate(number('daily_budget_usd'), number('days'));

  @override
  void onClose() {
    _typing?.cancel();
    _justMoved?.cancel();
    scroll.dispose();
    productField.dispose();
    for (final field in texts.values) {
      field.dispose();
    }
    super.onClose();
  }

  /* ------------------------------------------------------------ opening */

  void openService(ExpertService chosen, {required bool withForm}) {
    service = chosen;
    expert.value = list.expertOf(chosen);
    sent.value = list.sentFor(chosen);
    loadingExpert.value = false;
    _start(chosen.id, withForm);
  }

  void openExpert(AdExpert chosen, {required bool withForm}) {
    service = null;
    expert.value = chosen;
    sent.value = chosen.openRequest;
    loadingExpert.value = true;
    _start(chosen.id, withForm);
    unawaited(loadExpert());
  }

  void _start(int id, bool withForm) {
    _visit++;
    list.root.tracker.track('experts.profile_open', subjectId: id);
    expertProblem.value = '';
    asking.value = false;
    sending.value = false;
    if (withForm) ask();
  }

  Future<void> loadExpert() async {
    final visit = _visit;
    loadingExpert.value = true;
    expertProblem.value = '';
    final reply = await _repository.expert(expert.value!.id);
    if (isClosed || visit != _visit) return;
    loadingExpert.value = false;
    if (!reply.ok) {
      expertProblem.value = reply.problem('লোড করা যায়নি।');
      return;
    }
    expert.value = AdExpert.fromJson(reply.dataMap);
    sent.value ??= expert.value!.openRequest;
  }

  void ask() {
    if (sent.value != null) return;
    _fill();
    asking.value = true;
    _toTop();
    if (expert.value != null) {
      unawaited(loadSourcing());
      unawaited(_findProducts(''));
    }
  }

  void _toTop() {
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  /* -------------------------------------------------------------- draft */

  void _fill() {
    final saved = asMap(_storage.read<dynamic>(_draftKey));
    final at = DateTime.fromMillisecondsSinceEpoch(
      asNumber(saved['at']).toInt(),
    );
    final draft = DateTime.now().difference(at) > _draftAge
        ? const <String, dynamic>{}
        : saved;
    final written = asMap(draft['texts']);
    final chosen = asMap(draft['picked']);
    final person = expert.value;
    final least = person?.minDailyUsd ?? 0;
    for (final MapEntry(:key, :value) in texts.entries) {
      value.text =
          '${written[key] ?? switch (key) {
                'days' => '7',
                'daily_budget_usd' when least > 0 => '$least',
                _ => '',
              }}';
    }
    picked.value = {
      'campaign': 'message',
      'platform': person?.platforms.firstOrNull ?? 'facebook',
      'experience': 'none',
      'preferred_time': times.first,
      for (final MapEntry(:key, :value) in chosen.entries) key: '$value',
    };
    // The expert may have changed where they work.
    if (person != null &&
        person.platforms.isNotEmpty &&
        !person.platforms.contains(picked['platform'])) {
      picked['platform'] = person.platforms.first;
    }
    final kept = asMap(draft['product']);
    product.value = kept.isEmpty ? null : AdProduct.fromJson(kept);
    fromSourcing.value = (picked['sourcing_id'] ?? '').isNotEmpty;
    productField.clear();
    errors.clear();
    part.value = 0;
  }

  void _save() => unawaited(
    _storage.write(_draftKey, {
      'texts': {
        for (final MapEntry(:key, :value) in texts.entries) key: value.text,
      },
      'picked': {...picked},
      'product': product.value?.toJson(),
      'at': DateTime.now().millisecondsSinceEpoch,
    }),
  );

  /* ------------------------------------------------------------- filling */

  /// The text box [key] was typed in.
  void typed(String key) {
    errors.remove(key);
    _save();
  }

  void pick(String key, String value) {
    picked[key] = value;
    errors.remove(key);
    if (key == 'campaign') errors.remove('website_url');
    if (key == 'video') errors.remove('video_link');
    _save();
  }

  void chooseProduct(AdProduct? chosen) {
    product.value = chosen;
    picked.remove('sourcing_id');
    errors.remove('product_id');
    if (chosen?.hasVideo ?? false) {
      picked['video'] = 'product';
    } else if (picked['video'] == 'product') {
      picked.remove('video');
    }
    _save();
  }

  void switchSource() {
    fromSourcing.toggle();
    chooseProduct(null);
  }

  void typedProduct(String text) {
    _typing?.cancel();
    _typing = Timer(
      const Duration(milliseconds: 400),
      () => _findProducts(text.trim()),
    );
  }

  Future<void> _findProducts(String text) async {
    final search = ++_search;
    searching.value = true;
    final reply = await _repository.products(text);
    if (isClosed || search != _search) return;
    searching.value = false;
    productsProblem.value = reply.ok
        ? ''
        : reply.problem('প্রোডাক্ট আনা যায়নি।');
    products.value = asRows(
      reply.dataMap['products'],
    ).map(AdProduct.fromJson).toList();
  }

  Future<void> loadSourcing() async {
    final reply = await _repository.sourcingRequests();
    if (isClosed || !reply.ok) return;
    sourcing.value = {
      for (final row in asRows(reply.dataMap['requests']))
        if (!const {'rejected', 'withdrawn'}.contains(row['status']))
          '${row['id']}': '${row['product_name'] ?? ''}',
    };
  }

  /* ------------------------------------------------------------- sending */

  String _of(String key) => texts[key]!.text.trim();

  /// What is missing in part [index], before the server checks the whole form.
  Map<String, String> _missing(int index) {
    final wanted = expert.value?.minDailyUsd ?? 0;
    final least = wanted < 1 ? 1 : wanted;
    final days = number('days');
    return switch (index) {
      0 => {
        if (_of('page_link').isEmpty) 'page_link': 'আপনার পেজের লিংক দিন।',
        if (picked['campaign'] == 'purchase' && _of('website_url').isEmpty)
          'website_url':
              'পারচেজ ক্যাম্পেইনের জন্য ওয়েবসাইটের লিংক দিন, অথবা মেসেজ '
              'ক্যাম্পেইন বাছাই করুন।',
      },
      1 => {
        if (picked['category'] == null)
          'category': 'প্রোডাক্টের ধরন বাছাই করুন।',
        if (product.value == null && picked['sourcing_id'] == null)
          'product_id': 'একটি প্রোডাক্ট বাছাই করুন।',
        if (picked['video'] == null)
          'video': 'ভিডিও কোথা থেকে আসবে, বাছাই করুন।',
        if (picked['video'] == 'link' && _of('video_link').isEmpty)
          'video_link': 'ভিডিওর লিংক দিন।',
      },
      _ => {
        if (number('daily_budget_usd') < least)
          'daily_budget_usd': 'দৈনিক বাজেট কমপক্ষে ${banglaUsd(least)} দিন।',
        if (days < 1 || days > 90 || days != days.round())
          'days': '১ থেকে ৯০ দিনের মধ্যে দিন।',
      },
    };
  }

  Map<String, String> get _noBrief => {
    if (_of('brief').length < 5) 'brief': 'আপনার কী দরকার, একটু লিখুন।',
  };

  void go(int target, [Map<String, String> found = const {}]) {
    errors.value = {...found};
    if (target == part.value && found.isEmpty) return;
    part.value = target;
    _justMoved?.cancel();
    _justMoved = Timer(const Duration(milliseconds: 600), () {});
    _toTop();
  }

  /// The button at the end: the next part, or send.
  void next() {
    // A double tap would send the last part before it was read.
    if (sending.value || (_justMoved?.isActive ?? false)) return;
    if (expert.value == null) {
      errors.value = _noBrief;
      if (errors.isEmpty) unawaited(_send());
      return;
    }
    final found = {..._missing(part.value), if (isLast) ..._noBrief};
    if (found.isNotEmpty) {
      errors.value = found;
      return;
    }
    if (!isLast) return go(part.value + 1);
    for (var i = 0; i < parts.length; i++) {
      final missing = _missing(i);
      if (missing.isNotEmpty) return go(i, missing);
    }
    unawaited(_send());
  }

  Map<String, dynamic> get _form {
    String? optional(String key) => _of(key).isEmpty ? null : _of(key);
    final person = expert.value;
    return {
      if (person == null) 'service_id': service!.id else 'expert_id': person.id,
      'brief': _of('brief'),
      'preferred_time': picked['preferred_time'],
      if (person == null)
        'budget_note': ?optional('budget_note')
      else
        'details': {
          for (final key in const [
            'platform', 'campaign', 'category', 'video', 'experience', //
          ])
            key: picked[key],
          'page_link': _of('page_link'),
          'website_url': ?optional('website_url'),
          'product_id': ?product.value?.id,
          'sourcing_id': ?int.tryParse(picked['sourcing_id'] ?? ''),
          if (picked['video'] == 'link') 'video_link': _of('video_link'),
          'daily_budget_usd': number('daily_budget_usd'),
          'days': number('days').toInt(),
          if (picked['experience'] != 'none')
            'experience_note': ?optional('experience_note'),
        },
    };
  }

  Future<void> _send() async {
    final visit = _visit;
    final draft = _draftKey;
    final target = service?.id ?? expert.value!.id;
    sending.value = true;
    errors.clear();
    final reply = await _repository.request(_form);
    if (isClosed) return;
    // The lists know which requests are open, also when the answer got lost.
    if (reply.ok || reply.offline) await list.load();
    if (isClosed || visit != _visit) return;
    sending.value = false;
    final number = int.tryParse('${reply.dataMap['id']}') ?? _open();
    if (reply.ok || (reply.offline && number != null)) {
      await _storage.remove(draft);
      sent.value = number ?? 0;
      asking.value = false;
      _toTop();
      list.root.tracker.track('experts.hire_request', subjectId: target);
      showLeadSnack(
        'রিকোয়েস্ট পাঠানো হয়েছে! ResellerBrain আপনার সাথে যোগাযোগ করবে।',
      );
      return;
    }
    final found = {
      for (final MapEntry(:key, :value) in reply.fieldErrors.entries)
        key.replaceFirst('details.', ''): value,
    };
    errors.value = found;
    final where = expert.value == null
        ? -1
        : _fields.indexWhere((keys) => found.keys.any(keys.contains));
    if (where >= 0) go(where, found);
    showLeadSnack(
      where >= 0
          ? 'লাল লেখা ঘরগুলো ঠিক করুন।'
          : reply.problem('রিকোয়েস্ট পাঠানো যায়নি।'),
      error: true,
    );
  }

  int? _open() {
    final person = expert.value;
    if (person != null) {
      return list.allExperts
          .firstWhereOrNull((row) => row.id == person.id)
          ?.openRequest;
    }
    return list.services
        .firstWhereOrNull((row) => row.id == service!.id)
        ?.openRequest;
  }
}
