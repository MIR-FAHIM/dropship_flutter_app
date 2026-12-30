import 'dart:async';

import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../common/site_links.dart';
import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/on_return.dart';
import '../repository/claude_repository.dart';

/// Claude AI: connect their own Claude account and start questions. The chat
/// is in Claude; coming back from it shows the connection again.
class ClaudeController extends GetxController {
  ClaudeController(this._repository, this.root);

  final ClaudeRepository _repository;
  final RootDropshipperController root;

  final loading = true.obs;
  final problem = ''.obs;

  /// Null until the first answer.
  final info = Rxn<Map<String, dynamic>>();

  /// Which guide is open: the Claude app, or a computer.
  final onPhone = true.obs;
  final closing = false.obs;
  late final OnReturn _return;

  bool get connected => info.value?['connected'] == true;
  bool get canConnect => info.value?['can_connect'] == true;
  String get address => '${info.value?['address'] ?? ''}';

  static bool _owns(String path) => path == DropshipperPaths.claudeAi;

  @override
  void onInit() {
    super.onInit();
    ever(root.path, _opened);
    _return = OnReturn(root.path, _owns, load);
    _opened(root.path.value);
  }

  @override
  void onClose() {
    _return.dispose();
    super.onClose();
  }

  void _opened(String path) {
    if (_owns(path)) unawaited(load());
  }

  Future<void> load() async {
    final reply = await _repository.connection();
    if (isClosed) return;
    loading.value = false;
    if (reply.ok) {
      problem.value = '';
      info.value = reply.dataMap;
    } else if (info.value == null) {
      problem.value = reply.problem('Claude সংযোগের তথ্য আনা যায়নি।');
    }
  }

  Future<void> copyAddress() async {
    root.tracker.track('claude.copy_address');
    await Clipboard.setData(ClipboardData(text: address));
    showLeadSnack('ঠিকানা কপি হয়েছে');
  }

  Future<void> openSetup() async {
    root.tracker.track('claude.open', value: 'setup');
    await SiteLinks.open(Uri.https('claude.ai', '/customize/connectors'));
  }

  /// Claude may or may not put the question in its box, so it is copied too.
  Future<void> ask(String question) async {
    root.tracker.track('claude.ask', value: question);
    await Clipboard.setData(ClipboardData(text: question));
    showLeadSnack('প্রশ্ন কপি হয়েছে');
    await SiteLinks.open(Uri.https('claude.ai', '/new', {'q': question}));
  }

  Future<void> disconnect() async {
    if (closing.value) return;
    closing.value = true;
    final reply = await _repository.disconnect();
    if (isClosed) return;
    closing.value = false;
    if (!reply.ok) {
      showLeadSnack(
        reply.problem('সংযোগ বন্ধ করা যায়নি। আবার চেষ্টা করুন।'),
        error: true,
      );
      return;
    }
    root.tracker.track('claude.disconnect');
    showLeadSnack('সংযোগ বন্ধ হয়েছে');
    await load();
  }
}
