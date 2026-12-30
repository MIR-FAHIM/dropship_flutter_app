import 'dart:async';

import 'package:get/get.dart';

import '../modules/root/model/outside_page.dart';
import 'auth_service.dart';

/// Opens the page of a tapped push message or website link. When the panel is
/// not open yet (the app is starting, or nobody is signed in), the page waits
/// for it.
class OutsideLinkService extends GetxService {
  OutsideLinkService({required Stream<Uri> links}) {
    _links = links.listen(
      (link) => open(OutsidePage.ofLink(link)),
      onError: (Object _) {}, // A link that cannot be read opens nothing.
    );
  }

  final _auth = Get.find<AuthService>();
  late final StreamSubscription<Uri> _links;

  void Function(String page)? _open;
  void Function()? _news;
  String? _waiting;

  /// The dropshipper panel is there now. Returns the page that waited for it.
  String? attach({
    required void Function(String page) open,
    required void Function() news,
  }) {
    _open = open;
    _news = news;
    final page = _waiting;
    _waiting = null;
    return page;
  }

  /// The panel closed. Another one may have opened before that.
  void detach(void Function(String page) open) {
    if (_open != open) return;
    _open = null;
    _news = null;
  }

  void open(String? page) {
    if (page == null) return;
    final type = _auth.currentUser.value.userType;
    // These are pages of the dropshipper panel.
    if (_auth.isAuth && type != 'dropshipper') return;
    final openNow = _open;
    if (openNow == null) {
      _waiting = page;
    } else {
      openNow(page);
    }
  }

  void openPush(Map<String, dynamic> data) => open(OutsidePage.ofPush(data));

  /// A push message came while the app is open.
  void pushArrived() => _news?.call();

  @override
  void onClose() {
    unawaited(_links.cancel());
    super.onClose();
  }
}
