import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../../api_providers/json_api.dart';
import '../../../../services/auth_service.dart';
import '../../common/bangla.dart';
import '../model/take_care_case.dart';
import '../model/take_care_questions.dart';
import '../repository/take_care_repository.dart';
import 'link_fields.dart';

/// The three steps of the "Take Care Me" form. Unfinished answers stay on this
/// phone, per account, for 30 days.
class TakeCareFormController extends GetxController {
  TakeCareFormController(this._repository);

  final TakeCareRepository _repository;
  final _storage = GetStorage();

  static const _draftAge = Duration(days: 30);

  /// What was tapped: yes/no, choices, stars.
  final picked = <String, Object?>{}.obs;
  final texts = {
    for (final key in TakeCareQuestions.texts) key: TextEditingController(),
  };
  final links = LinkFields();

  final step = 0.obs;
  final problem = ''.obs;
  final sending = false.obs;

  /// The answers came from the draft of an earlier visit.
  final restored = false.obs;

  /// It was filled once and is waiting to be sent.
  bool isActive = false;

  TakeCareCase? _from;
  bool _keepsDraft = true;
  bool _touched = false;
  Timer? _justMoved;

  String get _draftKey =>
      'take_care_draft_${Get.find<AuthService>().currentUser.value.id}';

  Map<String, Object?> get answers => {
    ...picked,
    for (final MapEntry(:key, :value) in texts.entries) key: value.text,
    TakeCareQuestions.links: links.links,
  };

  @override
  void onClose() {
    _justMoved?.cancel();
    for (final field in texts.values) {
      field.dispose();
    }
    super.onClose();
  }

  /// [editing]: answers that were sent already. They are on the server, so no
  /// draft is kept.
  void start(TakeCareCase? from, {bool editing = false}) {
    _from = from;
    _keepsDraft = !editing;
    final draft = editing ? null : _draft();
    _fill(draft?.answers ?? _sent());
    step.value = draft?.step ?? 0;
    restored.value = draft != null;
    problem.value = '';
    _touched = false;
    isActive = true;
  }

  void startOver() {
    unawaited(_storage.remove(_draftKey));
    start(_from);
  }

  /// The answers the server has.
  Map<String, Object?> _sent() {
    final from = _from;
    if (from == null) return {};
    return TakeCareQuestions.usable({
      ...from.answers,
      if (asNumber(from.answers['facebook_page_count']) < 1)
        'facebook_page_count': '',
      TakeCareQuestions.links: from.pageLinks,
      'ecommerce_link': from.siteLink,
    });
  }

  void _fill(Map<String, Object?> answers) {
    picked.value = {
      for (final MapEntry(:key, :value) in answers.entries)
        if (!texts.containsKey(key) && key != TakeCareQuestions.links)
          key: value,
    };
    for (final MapEntry(:key, :value) in texts.entries) {
      value.text = '${answers[key] ?? ''}';
    }
    links.links = TakeCareQuestions.cleanLinks(
      answers[TakeCareQuestions.links],
    );
  }

  ({Map<String, Object?> answers, int step})? _draft() {
    final saved = asMap(_storage.read<dynamic>(_draftKey));
    final at = DateTime.fromMillisecondsSinceEpoch(
      asNumber(saved['at']).toInt(),
    );
    if (saved['answers'] is! Map || DateTime.now().difference(at) > _draftAge) {
      return null;
    }
    return (
      answers: TakeCareQuestions.usable(asMap(saved['answers'])),
      step: asNumber(saved['step']).toInt().clamp(0, 2),
    );
  }

  void _save() {
    if (!_keepsDraft || !_touched) return;
    unawaited(
      _storage.write(_draftKey, {
        'answers': answers,
        'step': step.value,
        'at': DateTime.now().millisecondsSinceEpoch,
      }),
    );
  }

  void pick(String key, Object value) {
    picked[key] = value;
    changed();
  }

  /// A text box was typed in.
  void changed() {
    _touched = true;
    _save();
  }

  void addLink() {
    links.add();
    changed();
  }

  void removeLink(TextEditingController field) {
    links.remove(field);
    changed();
  }

  void next() {
    problem.value = TakeCareQuestions.problem(step.value, answers);
    if (problem.isEmpty) _go(step.value + 1);
  }

  void back() {
    problem.value = '';
    if (step.value > 0) _go(step.value - 1);
  }

  void _go(int target) {
    step.value = target;
    _justMoved?.cancel();
    _justMoved = Timer(const Duration(milliseconds: 600), () {});
    _save();
  }

  /// The server's answer, or null when it was not sent or not accepted.
  Future<ApiReply?> send() async {
    // The second tap of a double tap on "next" lands on this button: not a
    // decision to send.
    if (sending.value || (_justMoved?.isActive ?? false)) return null;
    final answers = this.answers;
    for (var i = 0; i < TakeCareQuestions.steps.length; i++) {
      final missing = TakeCareQuestions.problem(i, answers);
      if (missing.isEmpty) continue;
      if (step.value != i) _go(i);
      problem.value = missing;
      return null;
    }
    problem.value = '';
    sending.value = true;
    final reply = await _repository.submitForm(
      TakeCareQuestions.payload(answers),
    );
    if (isClosed) return null;
    sending.value = false;
    if (!reply.ok) {
      problem.value = reply.problem('জমা দেওয়া যায়নি, আবার চেষ্টা করুন।');
      return null;
    }
    unawaited(_storage.remove(_draftKey));
    isActive = false;
    return reply;
  }
}
