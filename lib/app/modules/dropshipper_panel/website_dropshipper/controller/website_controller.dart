import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../../common/site_links.dart';
import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../model/partner_store.dart';
import '../repository/website_repository.dart';

/// My Website (API): the store, its keys and the webhook test. The keys are
/// shown and copied only: never tracked, saved or logged.
class WebsiteController extends GetxController {
  WebsiteController(this._repository, this.root);

  final WebsiteRepository _repository;
  final RootDropshipperController root;

  static const guide = '${SiteLinks.site}/developers/partner-api';

  final loading = true.obs;
  final problem = ''.obs;

  /// Null before the first save.
  final store = Rxn<PartnerStore>();

  final nameField = TextEditingController();
  final domainField = TextEditingController();
  final urlField = TextEditingController();
  final webhookField = TextEditingController();
  final active = true.obs;
  final errors = <String, String>{}.obs;

  final saving = false.obs;
  final testing = false.obs;
  final renewing = false.obs;
  final secretShown = false.obs;

  @override
  void onInit() {
    super.onInit();
    ever(root.path, _opened);
    _opened(root.path.value);
  }

  @override
  void onClose() {
    for (final field in [nameField, domainField, urlField, webhookField]) {
      field.dispose();
    }
    super.onClose();
  }

  void _opened(String path) {
    if (path != DropshipperPaths.myWebsite) return;
    secretShown.value = false;
    unawaited(load());
  }

  /// What is typed but not saved stays in the boxes.
  bool get _typed {
    final old = store.value;
    return nameField.text != (old?.name ?? '') ||
        domainField.text != (old?.domain ?? '') ||
        urlField.text != (old?.url ?? '') ||
        webhookField.text != (old?.webhook ?? '') ||
        active.value != (old?.active ?? true);
  }

  Future<void> load() async {
    final reply = await _repository.store();
    if (isClosed) return;
    loading.value = false;
    if (!reply.ok) {
      final text = reply.problem('স্টোরের তথ্য আনা যায়নি।');
      if (store.value == null) {
        problem.value = text;
      } else {
        showLeadSnack(text, error: true);
      }
      return;
    }
    problem.value = '';
    final typed = _typed;
    _show(reply, fill: !typed);
  }

  void _show(ApiReply reply, {required bool fill}) {
    final row = asMap(reply.dataMap['store']);
    if (row.isEmpty) return;
    final next = store.value = PartnerStore.fromJson(row);
    if (!fill) return;
    nameField.text = next.name;
    domainField.text = next.domain;
    urlField.text = next.url;
    webhookField.text = next.webhook;
    active.value = next.active;
  }

  Future<void> save() async {
    if (saving.value) return;
    errors.clear();
    if (nameField.text.trim().isEmpty) {
      errors['store_name'] = 'অনুগ্রহ করে আপনার স্টোরের নাম লিখুন';
      return;
    }
    saving.value = true;
    final reply = await _repository.save({
      'store_name': nameField.text.trim(),
      'store_domain': domainField.text.trim().toLowerCase(),
      'store_url': urlField.text.trim(),
      'webhook_url': webhookField.text.trim(),
      'is_active': active.value,
    });
    if (isClosed) return;
    saving.value = false;
    if (!reply.ok) {
      errors.value = reply.fieldErrors;
      showLeadSnack(reply.problem('সংরক্ষণ করতে সমস্যা হয়েছে'), error: true);
      return;
    }
    root.tracker.track('website.save');
    showLeadSnack('ওয়েবসাইট সেটিংস সফলভাবে সংরক্ষিত হয়েছে!');
    _show(reply, fill: true);
    // The answer may be without the store; the keys must be on the page.
    final again = await _repository.store();
    if (!isClosed && again.ok) _show(again, fill: true);
  }

  Future<void> renewSecret() async {
    if (renewing.value) return;
    renewing.value = true;
    final reply = await _repository.newSecret();
    if (isClosed) return;
    renewing.value = false;
    if (!reply.ok) {
      showLeadSnack(
        reply.problem('API Secret পরিবর্তন করা যায়নি'),
        error: true,
      );
      return;
    }
    root.tracker.track('website.regenerate_secret');
    showLeadSnack('নতুন API Secret জেনারেট হয়েছে!');
    await load();
  }

  Future<void> testWebhook() async {
    final now = store.value;
    if (now == null || testing.value) return;
    root.tracker.track('website.test_webhook');
    testing.value = true;
    final reply = await _repository.testWebhook(now);
    if (isClosed) return;
    testing.value = false;
    if (!reply.ok) {
      showLeadSnack(reply.problem('Webhook কানেকশন এরর'), error: true);
    } else if (reply.dataMap['success'] == false) {
      showLeadSnack(
        'আপনার ওয়েবসাইট ঠিক উত্তর দেয়নি (HTTP '
        '${reply.dataMap['http_status']})।',
        error: true,
      );
    } else {
      showLeadSnack('Webhook টেস্ট সফল হয়েছে! স্টোর রেসপন্স পাঠিয়েছে।');
    }
  }

  /// [name] goes to the activity report, never [text].
  Future<void> copyKey(String name, String text) async {
    root.tracker.track('website.copy_key', value: name);
    await _copy(name, text);
  }

  Future<void> copyGuide() => _copy('গাইডের লিংক', guide);

  Future<void> _copy(String name, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    showLeadSnack('$name ক্লিপবোর্ডে কপি করা হয়েছে!');
  }

  Future<void> openStore() async {
    final uri = Uri.tryParse(store.value?.url ?? '');
    if (uri != null && (uri.isScheme('https') || uri.isScheme('http'))) {
      await SiteLinks.open(uri);
    }
  }

  Future<void> askDeveloper() {
    String typed(TextEditingController field, String other) =>
        field.text.trim().isEmpty ? other : field.text.trim();
    return SiteLinks.openWhatsApp(
      'হ্যালো ResellerBrain টিম, আমি আমার dropship ই-কমার্স ওয়েবসাইট সেটআপ ও '
      'ডেভেলপার সহায়তা পেতে চাই।\n\n'
      'স্টোরের নাম: ${typed(nameField, 'আমার নতুন স্টোর')}\n'
      'ডোমেন: ${typed(domainField, 'এখনও ঠিক করিনি')}',
    );
  }
}
