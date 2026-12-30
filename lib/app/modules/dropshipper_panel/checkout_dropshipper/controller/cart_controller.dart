import 'dart:async';

import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../../services/auth_service.dart';
import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/ask_first.dart';
import '../model/cart_item.dart';
import '../repository/checkout_dropshipper_repository.dart';

class CartController extends GetxController {
  CartController(this._repository, this.root);

  final CheckoutDropshipperRepository _repository;
  final RootDropshipperController root;

  final items = <CartItem>[].obs;
  final loading = true.obs;
  final failed = false.obs;

  /// Id of the item that is being changed, or 0.
  final busy = 0.obs;

  int? get _userId => Get.find<AuthService>().currentUser.value.id;

  int get pieces => items.fold(0, (sum, item) => sum + item.qty);
  num get cost => items.fold(0, (sum, item) => sum + item.cost * item.qty);
  num get subtotal => items.fold(0, (sum, item) => sum + item.lineTotal);
  num get profit => subtotal - cost;

  int? get shopDistrictId => items
      .firstWhereOrNull((item) => item.shopDistrictId != null)
      ?.shopDistrictId;

  /// The first item that can not be ordered any more.
  CartItem? get unavailable =>
      items.firstWhereOrNull((item) => !item.product.orderable);

  @override
  void onInit() {
    super.onInit();
    ever(root.path, _opened);
    _opened(root.path.value);
  }

  void _opened(String path) {
    if (path == DropshipperPaths.cart || path == DropshipperPaths.checkout) {
      unawaited(load());
    }
  }

  Future<void> load() async {
    final userId = _userId;
    if (userId == null) return;
    loading.value = true;
    final reply = await _repository.cart(userId);
    if (isClosed) return;
    loading.value = false;
    failed.value = !reply.ok;
    if (!reply.ok) return;
    items.value = asRows(
      reply.dataMap['items'],
    ).map(CartItem.fromJson).toList();
    root.cartCount.value = pieces;
  }

  Future<void> _change(
    CartItem item,
    Future<ApiReply> Function() request,
    String failedText,
  ) async {
    if (busy.value != 0) return;
    busy.value = item.id;
    final reply = await request();
    if (isClosed) return;
    if (!reply.ok) showLeadSnack(reply.problem(failedText), error: true);
    // Also after a failure: another phone may have changed the cart.
    await load();
    busy.value = 0;
  }

  /// [page] is where it was changed: `cart` or `checkout`.
  Future<void> changeQty(CartItem item, int by, {required String page}) async {
    final qty = item.qty + by;
    if (qty < 1 || busy.value != 0) return;
    if (page == 'cart') {
      root.tracker.track(
        'cart.qty_change',
        subjectId: item.productId,
        value: by > 0 ? '+1' : '-1',
      );
    } else {
      root.tracker.track(
        'checkout.item_edit',
        subjectId: item.productId,
        value: 'qty $qty',
      );
    }
    await _change(
      item,
      () => _repository.setQty(item.id, qty),
      'পরিমাণ বদলানো যায়নি। আবার চেষ্টা করুন।',
    );
  }

  Future<void> remove(CartItem item, {required String page}) async {
    final sure = await askFirst(
      'কার্ট থেকে বাদ দেবেন?',
      text: item.product.name,
      yes: 'বাদ দিন',
    );
    if (!sure || isClosed) return;
    root.tracker.track(
      '$page.item_remove',
      subjectId: item.productId,
      value: '${item.id}',
    );
    await _change(
      item,
      () => _repository.removeItem(item.id),
      'পণ্যটি বাদ দেওয়া যায়নি। আবার চেষ্টা করুন।',
    );
  }

  Future<void> saveNote(CartItem item, String note) async {
    root.tracker.track('cart.note_save', value: '${item.id}');
    final reply = await _repository.setNote(item.id, note.trim());
    if (isClosed) return;
    showLeadSnack(
      reply.ok ? 'নোট সেভ হয়েছে' : reply.problem('নোট সেভ করা যায়নি'),
      error: !reply.ok,
    );
  }

  /// Null when it was added, else what went wrong.
  Future<String?> add(Map<String, dynamic> line) async {
    final reply = await _repository.addToCart({'user_id': _userId, ...line});
    if (reply.ok) unawaited(root.loadCart());
    return reply.ok ? null : reply.problem('কার্টে যোগ করা যায়নি।');
  }
}
