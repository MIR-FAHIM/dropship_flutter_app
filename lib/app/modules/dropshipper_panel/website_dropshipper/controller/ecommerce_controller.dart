import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../common/site_links.dart';
import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../../root/controller/root_dropshipper_controller.dart';
import '../repository/website_repository.dart';

/// Get Ecommerce Website: what they get, and three ways to ask for it.
class EcommerceController extends GetxController {
  EcommerceController(this._repository, this.root);

  final WebsiteRepository _repository;
  final RootDropshipperController root;

  static final demo = Uri.https('jashorebro.resellerbrain.com');

  final questionField = TextEditingController();
  final asking = false.obs;
  final sending = false.obs;

  @override
  void onClose() {
    questionField.dispose();
    super.onClose();
  }

  Future<void> interested() async {
    if (await _send()) {
      showLeadSnack('ধন্যবাদ! আমরা শীঘ্রই আপনার সাথে যোগাযোগ করব।');
    }
  }

  Future<void> ask() async {
    final question = questionField.text.trim();
    if (question.isEmpty) {
      showLeadSnack('আপনার প্রশ্নটি লিখুন', error: true);
      return;
    }
    if (await _send(question)) {
      showLeadSnack('আপনার প্রশ্ন পাঠানো হয়েছে। আমরা শীঘ্রই উত্তর দেব।');
      questionField.clear();
      asking.value = false;
    }
  }

  Future<bool> _send([String? question]) async {
    if (sending.value) return false;
    sending.value = true;
    final reply = await _repository.sendLead(question);
    if (isClosed) return false;
    sending.value = false;
    if (!reply.ok) {
      showLeadSnack(
        reply.problem('দুঃখিত, কিছু একটা সমস্যা হয়েছে। আবার চেষ্টা করুন।'),
        error: true,
      );
    }
    return reply.ok;
  }

  static Future<void> openDemo() => SiteLinks.open(demo);

  static Future<void> whatsApp() => SiteLinks.openWhatsApp(
    'হাই ResellerBrain, আপনাদের অটোমেটেড ই-কমার্স ওয়েবসাইট নিয়ে কিছু প্রশ্ন ছিল। '
    'প্যাকেজের দাম ও শুরু করার প্রক্রিয়া জানতে চাই।',
  );
}
