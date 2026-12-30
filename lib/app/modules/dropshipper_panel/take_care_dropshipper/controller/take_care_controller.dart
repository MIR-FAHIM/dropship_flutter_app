import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../../common/site_links.dart';
import '../../../../services/auth_service.dart';
import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../home_dropshipper/controller/home_dropshipper_controller.dart';
import '../model/take_care_case.dart';
import '../model/take_care_messages.dart';
import '../repository/take_care_repository.dart';
import 'link_fields.dart';
import 'take_care_form_controller.dart';

/// Take Care: the form first, then the setup tasks and how far they are.
class TakeCareController extends GetxController {
  TakeCareController(this._repository, this.root, this.form);

  final TakeCareRepository _repository;
  final RootDropshipperController root;
  final TakeCareFormController form;

  /// Null when they are not in the program yet.
  final care = Rxn<TakeCareCase>();
  final loaded = false.obs;
  final loadProblem = ''.obs;

  /// The API takes only dropshipper accounts.
  final wrongAccount = false.obs;

  final editing = false.obs;
  final scroll = ScrollController();

  /* Tasks */
  final pages = LinkFields();
  final siteField = TextEditingController();
  final saving = false.obs;

  /* WhatsApp messages */
  final picked = RxnString();
  final messageField = TextEditingController();
  final message = ''.obs;

  bool get needsForm => editing.value || (care.value?.needsForm ?? true);

  @override
  void onInit() {
    super.onInit();
    // A new step starts at its first question.
    ever(form.step, (_) => _toTop());
    ever(root.path, _opened);
    _opened(root.path.value);
  }

  @override
  void onClose() {
    scroll.dispose();
    siteField.dispose();
    messageField.dispose();
    super.onClose();
  }

  void _toTop() {
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  void _opened(String path) {
    if (path == DropshipperPaths.takeCare) unawaited(load());
  }

  Future<void> load() async {
    final reply = await _repository.show();
    if (isClosed) return;
    wrongAccount.value = reply.status == 403;
    loadProblem.value = reply.ok
        ? ''
        : reply.problem('লোড করা যায়নি। আবার চেষ্টা করুন।');
    if (reply.ok) _received(reply);
  }

  void _received(ApiReply reply) {
    final json = reply.dataMap['case'];
    final before = care.value;
    final now = json is Map ? TakeCareCase.fromJson(asMap(json)) : null;
    // Links that are being typed stay, unless the saved ones changed.
    if (!listEquals(before?.pageLinks, now?.pageLinks)) {
      pages.links = now?.pageLinks ?? const [];
    }
    if (before?.siteLink != now?.siteLink) siteField.text = now?.siteLink ?? '';
    care.value = now;
    if ((now?.needsForm ?? true) && !form.isActive) form.start(now);
    loaded.value = true;
  }

  /// The homepage shows the next task too.
  void _tellHome() {
    if (Get.isRegistered<HomeDropshipperController>() &&
        !Get.isPrepared<HomeDropshipperController>()) {
      unawaited(Get.find<HomeDropshipperController>().loadTakeCare());
    }
  }

  void startEdit() {
    form.start(care.value, editing: true);
    editing.value = true;
    _toTop();
  }

  void cancelEdit() {
    editing.value = false;
    form.isActive = false;
    _toTop();
  }

  Future<void> sendForm() async {
    final reply = await form.send();
    if (reply == null || isClosed) return;
    root.tracker.track('takecare.submit');
    editing.value = false;
    _received(reply);
    _toTop();
    _tellHome();
    showLeadSnack(reply.message.isEmpty ? 'ধন্যবাদ!' : reply.message);
  }

  Future<void> _saveTask(Map<String, dynamic> body) async {
    if (saving.value) return;
    saving.value = true;
    final reply = await _repository.updateTasks(body);
    if (isClosed) return;
    saving.value = false;
    if (!reply.ok) {
      showLeadSnack(reply.problem('সেভ করা যায়নি'), error: true);
      return;
    }
    root.tracker.track('takecare.task_update');
    _received(reply);
    _tellHome();
    showLeadSnack(reply.message.isEmpty ? 'সেভ হয়েছে' : reply.message);
  }

  Future<void> savePages() => _saveTask({'facebook_page_links': pages.links});

  Future<void> saveSite() =>
      _saveTask({'ecommerce_link': siteField.text.trim()});

  Future<void> setWhatsAppInstalled(bool value) =>
      _saveTask({'whatsapp_business_done': value});

  /* -------------------------------------------------------- messages */

  /// "Start again" is only for a paused program.
  List<TakeCareMessage> get messages => [
    for (final message in takeCareMessages)
      if (message.key != 'restart' || (care.value?.isPaused ?? false)) message,
  ];

  void pickMessage(TakeCareMessage value) {
    final id = Get.find<AuthService>().currentUser.value.id;
    final links = care.value?.pageLinks ?? const <String>[];
    picked.value = value.key;
    messageField.text = message.value = [
      value.text,
      '',
      '— ${root.name}${id == null ? '' : ' (ID: $id)'}',
      if (links.isNotEmpty) 'আমার পেজ: ${links.join(', ')}',
    ].join('\n');
  }

  void sendMessage() {
    final text = messageField.text.trim();
    if (text.isEmpty) return;
    root.tracker.contact('whatsapp');
    SiteLinks.openWhatsApp(text);
  }
}
