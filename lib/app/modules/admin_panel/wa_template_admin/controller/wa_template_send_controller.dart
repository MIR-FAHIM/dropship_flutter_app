import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../services/auth_service.dart';
import '../model/wa_ready_message.dart';
import '../model/wa_template_model.dart';
import '../repository/wa_template_repository.dart';

/// 01XXXXXXXXX / 8801XXXXXXXXX / +880 1XXX → https://wa.me/8801XXXXXXXXX?text=…
/// (same rule as the web `buildWaLink`).
Uri? waLinkFor(String? phone, [String? text]) {
  var n = (phone ?? '').replaceAll(RegExp(r'\D'), '');
  if (n.isEmpty) return null;
  if (n.startsWith('0')) {
    n = '88$n';
  } else if (n.length == 10 && n.startsWith('1')) {
    n = '880$n';
  }
  final uri = Uri.https('wa.me', '/$n');
  return text == null || text.isEmpty
      ? uri
      : uri.replace(queryParameters: {'text': text});
}

/// State of one "WhatsApp message" sheet: pick a template, see it filled in
/// for this person by the server, edit, then open WhatsApp or copy.
/// Every use is saved (`templates/use`), which also logs the lead contact and
/// marks an ecommerce lead as contacted — like the web.
class WaTemplateSendController extends GetxController {
  WaTemplateSendController({
    required this.targetType,
    this.targetId,
    this.phone,
    this.name,
    this.audiences = const [],
    this.readyMessages = const [],
    int startWith = 0,
    WaTemplateRepository? repository,
    AuthService? authService,
  }) : readyIndex = startWith.obs,
       _repository = repository ?? WaTemplateRepository(),
       _authService = authService ?? Get.find<AuthService>();

  /// lead | ecommerce_lead | user | wa_conversation | phone
  final String targetType;
  final int? targetId;
  final String? phone;
  final String? name;
  final List<String> audiences;

  /// When given, only these are offered, not the saved templates.
  final List<WaReadyMessage> readyMessages;
  final RxInt readyIndex;

  final WaTemplateRepository _repository;
  final AuthService _authService;

  final templates = <WaTemplateModel>[].obs;
  final recent = <WaTemplateSendModel>[].obs;
  final isLoadingTemplates = false.obs;
  final isRendering = false.obs;
  final selectedId = RxnInt();
  final missing = <String>[].obs;
  final contextPhone = RxnString();
  final contextName = RxnString();
  final contextAudiences = <String>[].obs;
  final hasText = false.obs;
  final textController = TextEditingController();
  final searchController = TextEditingController();
  final search = ''.obs;

  String? get _token {
    final token = _authService.currentUser.value.token;
    return token == null || token.isEmpty ? null : token;
  }

  String? get toPhone =>
      (contextPhone.value?.isNotEmpty ?? false) ? contextPhone.value : phone;
  String? get toName =>
      (contextName.value?.isNotEmpty ?? false) ? contextName.value : name;

  List<String> get _audienceList =>
      {...audiences, ...contextAudiences}.where((a) => a.isNotEmpty).toList();

  List<WaTemplateModel> get visibleTemplates {
    final q = search.value.trim().toLowerCase();
    if (q.isEmpty) return templates;
    return templates
        .where((t) => '${t.name} ${t.body}'.toLowerCase().contains(q))
        .toList();
  }

  @override
  void onInit() {
    super.onInit();
    textController.addListener(
      () => hasText.value = textController.text.trim().isNotEmpty,
    );
    searchController.addListener(() => search.value = searchController.text);
    unawaited(_start());
  }

  @override
  void onClose() {
    textController.dispose();
    searchController.dispose();
    super.onClose();
  }

  Future<void> _start() async {
    if (readyMessages.isNotEmpty) pickReady(readyIndex.value);
    final token = _token;
    if (token == null) return;
    if (readyMessages.isNotEmpty) return _loadRecent(token);
    // Who is this? (phone, name and which audiences suit them)
    try {
      final response = await _repository.render(_targetBody(), token);
      final data = response['data'];
      if (response['status'] == 'success' && data is Map) {
        final r = WaRenderResult.fromJson(Map<String, dynamic>.from(data));
        contextPhone.value = r.phone;
        contextName.value = r.name;
        contextAudiences.assignAll(r.audiences);
      }
    } catch (_) {
      // Falls back to the phone and name we were given.
    }
    unawaited(_loadRecent(token));
    await _loadTemplates(token);
  }

  Map<String, dynamic> _targetBody() => {
    'target_type': targetType,
    if (targetId != null) 'target_id': targetId,
    if ((phone ?? '').isNotEmpty) 'phone': phone,
  };

  Future<void> _loadTemplates(String token) async {
    isLoadingTemplates.value = true;
    try {
      final list = _audienceList;
      final response = await _repository.getTemplates({
        'active': '1',
        if (list.isNotEmpty) 'audience': list.join(','),
      }, token);
      if (response['status'] == 'success') {
        templates.assignAll(
          (response['data'] as List? ?? const []).whereType<Map>().map(
            (e) => WaTemplateModel.fromJson(Map<String, dynamic>.from(e)),
          ),
        );
      }
    } catch (_) {
      // "Write your own" still works.
    } finally {
      isLoadingTemplates.value = false;
    }
  }

  Future<void> _loadRecent(String token) async {
    if (targetId == null) return;
    try {
      final response = await _repository.getSends({
        'target_type': targetType,
        'target_id': '$targetId',
        'limit': '3',
      }, token);
      if (response['status'] == 'success') {
        recent.assignAll(
          (response['data'] as List? ?? const []).whereType<Map>().map(
            (e) => WaTemplateSendModel.fromJson(Map<String, dynamic>.from(e)),
          ),
        );
      }
    } catch (_) {}
  }

  void pickReady(int index) {
    readyIndex.value = index;
    textController.text = readyMessages[index].body;
  }

  /// Stops a "new password" message that has no password in it.
  String? get _notReady =>
      readyMessages.isNotEmpty &&
          WaReadyMessage.needsPassword(textController.text)
      ? 'মেসেজে আগে নতুন পাসওয়ার্ডটি লিখুন'
      : null;

  /// Fill the chosen template for this person (null = write your own).
  Future<String?> pick(WaTemplateModel? template) async {
    selectedId.value = template?.id;
    missing.clear();
    if (template == null) {
      textController.clear();
      return null;
    }
    final token = _token;
    if (token == null) return 'Your login session is missing an access token.';
    isRendering.value = true;
    try {
      final response = await _repository.render({
        ..._targetBody(),
        'template_id': template.id,
      }, token);
      final data = response['data'];
      if (response['status'] != 'success' || data is! Map) {
        return response['message']?.toString() ?? 'টেমপ্লেট লোড করা যায়নি';
      }
      final r = WaRenderResult.fromJson(Map<String, dynamic>.from(data));
      textController.text = r.text;
      missing.assignAll(r.missing);
      return null;
    } catch (_) {
      return 'টেমপ্লেট লোড করা যায়নি';
    } finally {
      isRendering.value = false;
    }
  }

  Future<void> _record(String channel) async {
    final token = _token;
    if (token == null) return;
    try {
      await _repository.recordUse({
        if (selectedId.value != null) 'template_id': selectedId.value,
        ..._targetBody(),
        if ((toPhone ?? '').isNotEmpty) 'phone': toPhone,
        'channel': channel,
        'body': readyMessages.isEmpty
            ? textController.text
            : readyMessages[readyIndex.value].withoutPassword(
                textController.text,
              ),
      }, token);
    } catch (_) {
      // Saving the history must never block contacting the person.
    }
  }

  /// Opens WhatsApp with the message. Returns an error message or null.
  Future<String?> openWhatsApp() async {
    if (_notReady != null) return _notReady;
    final text = textController.text.trim();
    final uri = waLinkFor(toPhone, text);
    if (uri == null) return 'এই ব্যক্তির কোনো ফোন নম্বর নেই';
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!opened) return 'WhatsApp খোলা যায়নি';
    // An empty chat still counts as contacting a lead.
    if (text.isNotEmpty || targetType == 'lead') {
      await _record('wa_link');
    }
    return null;
  }

  /// Returns an error message or null.
  Future<String?> copy() async {
    final text = textController.text;
    if (text.trim().isEmpty) return 'মেসেজ খালি';
    if (_notReady != null) return _notReady;
    await Clipboard.setData(ClipboardData(text: text));
    unawaited(_record('copy'));
    return null;
  }
}
