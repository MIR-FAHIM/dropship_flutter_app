import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../routes/app_pages.dart';

class AuthSession {
  const AuthSession() : _data = const {};

  AuthSession.fromJson(Map<String, dynamic> json)
    : _data = Map.unmodifiable(json);

  final Map<String, dynamic> _data;

  String? get token =>
      _data['token'] is String ? _data['token'] as String : null;

  int? get id {
    final nestedUser = _data['user'];
    final value = _data['id'] ?? (nestedUser is Map ? nestedUser['id'] : null);
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  String? get userType {
    final directType = _data['user_type'];
    if (directType is String) return directType;

    final user = _data['user'];
    if (user is Map && user['user_type'] is String) {
      return user['user_type'] as String;
    }
    return null;
  }

  Map<String, dynamic> toJson() => Map.of(_data);
}

class AuthService extends GetxService {
  AuthService({
    Future<Map<String, dynamic>> Function()? requestRefresh,
    Future<void> Function()? requestLogout,
    void Function()? onSignedOut,
  }) : _requestRefresh = requestRefresh,
       _requestLogout = requestLogout,
       _onSignedOut = onSignedOut;

  static const _currentUserKey = 'current_user';
  static const _usedKey = 'used';
  static const _alreadyLoggedKey = 'alreadyLogged';

  final _box = GetStorage();
  final Future<Map<String, dynamic>> Function()? _requestRefresh;
  final Future<void> Function()? _requestLogout;
  final void Function()? _onSignedOut;

  final currentUser = const AuthSession().obs;
  final used = false.obs;
  final newAccessToken = ''.obs;
  final alreadyLogged = false.obs;

  /// Await before registering the service so consumers see the restored session.
  Future<AuthService> init() async {
    await _box.initStorage;
    getLogged();
    getUsed();
    getCurrentUser();
    return this;
  }

  Future<void> updateToken(String newToken) async {
    await setUser(
      AuthSession.fromJson({...currentUser.value.toJson(), 'token': newToken}),
    );
    newAccessToken.value = newToken;
  }

  Future<void> setUser(AuthSession session) async {
    _handlingExpiry = false;
    await _box.write(_currentUserKey, session.toJson());
    getCurrentUser();
  }

  Future<void> setFirstUseOrNot() async {
    await _box.write(_usedKey, true);
    getUsed();
  }

  Future<void> setFirstLoggedOrNot() async {
    await _box.write(_alreadyLoggedKey, true);
    getLogged();
  }

  void getLogged() {
    alreadyLogged.value = _box.read(_alreadyLoggedKey) == true;
  }

  void getUsed() {
    used.value = _box.read(_usedKey) == true;
  }

  void getCurrentUser() {
    final json = _box.read(_currentUserKey);
    currentUser.value = json is Map<String, dynamic>
        ? AuthSession.fromJson(json)
        : const AuthSession();
  }

  Future<void> logOutApi(bool removeLoggedIn) async {
    try {
      await _requestLogout?.call();
    } finally {
      await removeCurrentUser(removeLoggedIn);
    }
  }

  Future<void> removeCurrentUser(bool removeLoggedIn) async {
    await _box.remove(_currentUserKey);
    getCurrentUser();
    newAccessToken.value = '';
    if (removeLoggedIn) {
      await _box.remove(_alreadyLoggedKey);
      getLogged();
    }
    _onSignedOut?.call();
  }

  bool get isAuth => currentUser.value.token?.isNotEmpty ?? false;

  bool _handlingExpiry = false;

  static const expiredNotice =
      'আপনার লগইনের মেয়াদ শেষ হয়েছে। অনুগ্রহ করে আবার লগইন করুন।';
  static const blockedNotice =
      'আপনার অ্যাকাউন্ট নিষ্ক্রিয় বা ব্লক করা হয়েছে। '
      'সাহায্যের জন্য সাপোর্টে যোগাযোগ করুন।';

  String? _loginNotice;

  /// Why the user was signed out. The login page shows it once.
  String? takeLoginNotice() {
    final notice = _loginNotice;
    _loginNotice = null;
    return notice;
  }

  /// The panel page that is open now, kept up to date by the panel.
  String? panelPage;
  ({int? userId, String page})? _returnTo;

  /// The page that was open when the login expired, once, for the same user.
  String? takeReturnPage() {
    final target = _returnTo;
    _returnTo = null;
    return target != null && target.userId == currentUser.value.id
        ? target.page
        : null;
  }

  /// Called by the HTTP layer when the API rejects the stored token, or when
  /// the account is [blocked]. Clears the session and sends the user to login.
  /// Several requests failing at once only trigger this one time; the guard
  /// resets on the next login.
  Future<void> handleSessionExpired({bool blocked = false}) async {
    if (_handlingExpiry) return;
    _handlingExpiry = true;
    _loginNotice = blocked ? blockedNotice : expiredNotice;
    final page = panelPage;
    _returnTo = blocked || page == null
        ? null
        : (userId: currentUser.value.id, page: page);
    panelPage = null;
    try {
      await removeCurrentUser(true);
    } catch (_) {
      // Storage errors must not stop the redirect to login.
    }
    _goToLogin();
  }

  /// User-initiated logout from any panel.
  Future<void> signOut() async {
    panelPage = null;
    _returnTo = null;
    try {
      await removeCurrentUser(true);
    } catch (_) {}
    _goToLogin();
  }

  void _goToLogin() {
    if (Get.currentRoute == Routes.LOGIN) return;
    try {
      Get.offAllNamed(Routes.LOGIN);
    } catch (_) {
      // No navigator yet (e.g. very early startup); splash will route.
    }
  }

  Future<void> refreshToken() async {
    final requestRefresh = _requestRefresh;
    if (requestRefresh == null || !isAuth) return;

    final session = currentUser.value;
    final response = await requestRefresh();
    if (!identical(currentUser.value, session)) return;

    final token = response['access_token'];
    if (response['code'] == 200 && token is String && token.isNotEmpty) {
      await updateToken(token);
    } else if (response['message'] == 'Invalid or expired refresh token' ||
        response['message'] == 'Invalid Token.') {
      await handleSessionExpired();
    }
  }
}
