import 'dart:async';

import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../model/fb_page.dart';
import '../repository/facebook_repository.dart';
import 'facebook_pages_controller.dart';

/// Back from the Facebook login: which pages to connect, or what went wrong.
class FacebookChooseController extends GetxController {
  FacebookChooseController(this._repository, this.root);

  final FacebookRepository _repository;
  final RootDropshipperController root;

  /// The finished login. Empty: nothing to choose.
  final key = ''.obs;
  final loading = false.obs;
  final saving = false.obs;
  final choices = <FbChoice>[].obs;
  final picked = <String>{}.obs;

  /// Why there are no pages to choose from
  final problem = ''.obs;

  static const _expired =
      'কানেকশনের সময় শেষ হয়ে গেছে। আবার "Facebook দিয়ে কানেক্ট করুন" চাপুন।';
  static const _failed =
      'Facebook-এর সাথে কানেক্ট করা যায়নি। কিছুক্ষণ পর আবার চেষ্টা করুন।';
  static const _errors = {
    'cancelled':
        'আপনি Facebook-এ অনুমতি দেননি। আবার চেষ্টা করতে নিচের বাটনে চাপুন।',
    'expired': _expired,
    'no_pages':
        'আপনার Facebook অ্যাকাউন্টে কোনো পেজ পাওয়া যায়নি। আগে Facebook-এ একটি '
        'পেজ খুলুন, অথবা লগইনের সময় পেজটি বাছাই করুন।',
    'failed': _failed,
  };

  @override
  void onInit() {
    super.onInit();
    ever(root.path, _opened);
    _opened(root.path.value);
  }

  void _opened(String path) {
    final query = FacebookPagesController.owns(path)
        ? Uri.parse(path).queryParameters
        : const <String, String>{};
    problem.value = _errors[query['fb_error']] ?? '';
    final next = query['connect'] ?? '';
    if (next == key.value) return;
    key.value = next;
    choices.clear();
    picked.clear();
    if (next.isNotEmpty) unawaited(load());
  }

  Future<void> load() async {
    final asked = key.value;
    loading.value = true;
    final reply = await _repository.pending(asked);
    if (isClosed || asked != key.value) return;
    loading.value = false;
    if (!reply.ok) {
      problem.value = reply.status == 410 ? _expired : _failed;
      return;
    }
    choices.value = asRows(
      reply.body['data'],
    ).map(FbChoice.fromJson).where((page) => page.id.isNotEmpty).toList();
    picked.assignAll([
      for (final page in choices)
        if (page.canPost) page.id,
    ]);
  }

  void toggle(FbChoice page) {
    if (!page.canPost || saving.value) return;
    if (!picked.remove(page.id)) picked.add(page.id);
  }

  Future<void> save() async {
    if (saving.value || picked.isEmpty) return;
    saving.value = true;
    final reply = await _repository.choose(key.value, picked.toList());
    if (isClosed) return;
    saving.value = false;
    if (!reply.ok) {
      showLeadSnack(
        reply.status == 410
            ? _expired
            : reply.problem('পেজ কানেক্ট করা যায়নি'),
        error: true,
      );
      return;
    }
    showLeadSnack('পেজ কানেক্ট হয়েছে');
    done();
  }

  /// To the list of pages, which loads again.
  void done() => root.path.value = DropshipperPaths.facebookPages;
}
