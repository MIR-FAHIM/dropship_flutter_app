import 'dart:async';

import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../../common/site_links.dart';
import '../../../../services/auth_service.dart';
import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../model/product.dart';
import '../repository/products_dropshipper_repository.dart';
import '../service/product_files.dart';

enum ProductTab {
  images('images', 'ছবি'),
  social('social_content', 'সোশ্যাল কনটেন্ট'),
  questions('qa_assistant', 'প্রশ্নোত্তর');

  const ProductTab(this.code, this.label);

  /// Name in the activity report, as on the website.
  final String code;
  final String label;
}

typedef SocialCaption = ({int id, String title, String platform, String html});
typedef ProductQuestion = ({int id, String question, String html});

class ProductDetailsController extends GetxController {
  ProductDetailsController(this._repository, this.root, this._files);

  final ProductsDropshipperRepository _repository;
  final RootDropshipperController root;
  final ProductFiles _files;

  static final _address = RegExp(r'^/app/productdetails/(\d+)');

  final id = 0.obs;
  final product = Rxn<Product>();
  final loading = true.obs;

  /// What to tell when the product could not be opened, or empty.
  final problem = ''.obs;

  final photo = 0.obs;
  final tab = ProductTab.images.obs;

  /// Attribute name → chosen variant id
  final chosen = <String, int>{}.obs;

  /// Null while loading; the lists load when their tab is opened.
  final captions = Rxn<List<SocialCaption>>();
  final captionsFailed = false.obs;
  final platform = 'all'.obs;
  final questions = Rxn<List<ProductQuestion>>();
  final questionsFailed = false.obs;

  /// Files are being downloaded.
  final busy = false.obs;

  @override
  void onInit() {
    super.onInit();
    ever(root.path, _opened);
    _opened(root.path.value);
  }

  void _opened(String path) {
    final wanted = int.tryParse(_address.firstMatch(path)?[1] ?? '');
    if (wanted == null || (wanted == id.value && product.value != null)) return;
    id.value = wanted;
    product.value = null;
    photo.value = 0;
    tab.value = ProductTab.images;
    chosen.clear();
    captions.value = null;
    questions.value = null;
    platform.value = 'all';
    unawaited(load());
  }

  Future<void> load() async {
    final wanted = id.value;
    final userId = Get.find<AuthService>().currentUser.value.id;
    if (userId == null) return;
    loading.value = true;
    problem.value = '';
    final reply = await _repository.details(wanted, userId);
    if (isClosed || wanted != id.value) return;
    loading.value = false;
    if (reply.ok && reply.dataMap.isNotEmpty) {
      product.value = Product.fromJson(reply.dataMap);
    } else {
      problem.value = reply.status == 404
          ? 'এই পণ্যটি আর নেই।'
          : reply.offline
          ? reply.problem('')
          : 'পণ্যের তথ্য আনা যায়নি। আবার চেষ্টা করুন।';
    }
  }

  void _track(String code, [String? value]) =>
      root.tracker.track(code, subjectId: id.value, value: value);

  /// The post itself has its own page.
  void postToFacebook() => _track('facebook.post_open');

  /* -------------------------------------------------------------- tabs */

  void openTab(ProductTab value) {
    if (value != tab.value) _track('product.tab_open', value.code);
    tab.value = value;
    if (value == ProductTab.social && captions.value == null) {
      unawaited(loadCaptions());
    }
    if (value == ProductTab.questions && questions.value == null) {
      unawaited(loadQuestions());
    }
  }

  Future<void> loadCaptions() async {
    final wanted = id.value;
    captionsFailed.value = false;
    final reply = await _repository.captions(wanted);
    if (isClosed || wanted != id.value) return;
    captionsFailed.value = !reply.ok;
    if (!reply.ok) return;
    captions.value = [
      for (final row in asRows(reply.dataMap['text_contents']))
        (
          id: int.tryParse('${row['id']}') ?? 0,
          title: '${row['title'] ?? ''}',
          platform: '${row['platform'] ?? 'general'}'.toLowerCase(),
          html: '${row['content'] ?? ''}',
        ),
    ];
  }

  Future<void> loadQuestions() async {
    final wanted = id.value;
    questionsFailed.value = false;
    final reply = await _repository.questions(wanted);
    if (isClosed || wanted != id.value) return;
    questionsFailed.value = !reply.ok;
    if (!reply.ok) return;
    questions.value = [
      for (final row in asRows(reply.dataMap['qas']))
        (
          id: int.tryParse('${row['id']}') ?? 0,
          question: '${row['question'] ?? ''}',
          html: '${row['answer'] ?? ''}',
        ),
    ];
  }

  void choosePlatform(String value) {
    _track('social.platform_switch', value);
    platform.value = value;
  }

  void questionOpened(ProductQuestion item) =>
      _track('qa.expand', '${item.id}');

  void chooseVariant(String group, ProductVariant variant) {
    if (chosen[group] == variant.id) {
      chosen.remove(group);
      return;
    }
    _track('product.variant_select', '$group: ${variant.label}');
    chosen[group] = variant.id;
  }

  /* -------------------------------------------------------------- copy */

  Future<void> _copy(String text, String done) async {
    if (text.trim().isEmpty) {
      showLeadSnack('কপি করার মতো কিছু নেই', warning: true);
      return;
    }
    await Clipboard.setData(ClipboardData(text: text));
    showLeadSnack(done);
  }

  Future<void> copyTitle() {
    _track('product.copy_title');
    return _copy(product.value?.name ?? '', 'টাইটেল কপি হয়েছে');
  }

  Future<void> copyDescription() {
    _track('product.copy_description');
    return _copy(product.value?.description ?? '', 'ডেসক্রিপশন কপি হয়েছে');
  }

  Future<void> copySku() => _copy(product.value?.sku ?? '', 'SKU কপি হয়েছে');

  Future<void> copyCaption(SocialCaption item) {
    _track('social.copy_caption', platform.value);
    return _copy(plainText(item.html), 'ক্যাপশন কপি হয়েছে');
  }

  Future<void> copyAnswer(ProductQuestion item, {bool withQuestion = false}) {
    _track('qa.copy_answer');
    final answer = plainText(item.html);
    return _copy(
      withQuestion ? 'প্রশ্ন: ${item.question}\nউত্তর: $answer' : answer,
      withQuestion ? 'প্রশ্ন ও উত্তর কপি হয়েছে' : 'উত্তর কপি হয়েছে',
    );
  }

  Future<void> copyVideoLink(ProductVideo video) {
    _track('product.video_copy_link', video.provider);
    return _copy(video.url, 'লিংক কপি হয়েছে');
  }

  /* ------------------------------------------------------------- files */

  Future<void> savePhotos(List<String> urls) {
    _track('product.download_assets');
    return _save(urls, 'ছবি গ্যালারিতে সেভ হয়েছে');
  }

  Future<void> saveVideo(ProductVideo video) {
    _track('product.video_download', video.provider);
    return _save([video.url], 'ভিডিও গ্যালারিতে সেভ হয়েছে', video: true);
  }

  Future<void> _save(
    List<String> urls,
    String done, {
    bool video = false,
  }) async {
    if (busy.value || urls.isEmpty) return;
    busy.value = true;
    final result = await _files.save(urls, video: video);
    if (isClosed) return;
    busy.value = false;
    switch (result) {
      case SaveResult.saved:
        showLeadSnack(done);
      case SaveResult.noPermission:
        showLeadSnack(
          'গ্যালারিতে সেভ করতে ফোনের সেটিংস থেকে অনুমতি দিন।',
          warning: true,
        );
      case SaveResult.failed:
        showLeadSnack('সেভ করা যায়নি। আবার চেষ্টা করুন।', error: true);
    }
  }

  /// Photos and text to Facebook, WhatsApp or any other app. The price is left
  /// out: it is what the dropshipper pays, not the customer.
  Future<void> share() async {
    final item = product.value;
    if (item == null || busy.value) return;
    _track('product.download_assets');
    busy.value = true;
    final text = [
      item.name,
      item.description,
    ].where((t) => t.isNotEmpty).join('\n\n');
    final done = await _files.share(item.images.take(10).toList(), text);
    if (isClosed) return;
    busy.value = false;
    if (!done) {
      showLeadSnack('শেয়ার করা যায়নি। আবার চেষ্টা করুন।', error: true);
    }
  }

  Future<void> playVideo(ProductVideo video) {
    _track('product.video_play', video.provider);
    return SiteLinks.open(Uri.parse(video.url));
  }

  /* ------------------------------------------------------------- order */

  void quickOrder() {
    _track('product.quick_order_open');
    root.open(DropshipperPaths.quickOrder(id.value));
  }

  void askSupport() {
    final item = product.value;
    if (item == null) return;
    SiteLinks.openWhatsApp(
      'এই পণ্যটি সম্পর্কে জানতে চাই: ${item.name}'
      '${item.sku.isEmpty ? '' : ' (SKU: ${item.sku})'}',
    );
  }
}
