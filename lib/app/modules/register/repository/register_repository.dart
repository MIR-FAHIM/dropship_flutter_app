import '../../../api_providers/json_api.dart';

/// Public sign-up endpoints, the same ones the website's register page uses.
class RegisterRepository {
  const RegisterRepository([this._api = const JsonApi()]);

  final JsonApi _api;

  /// → {user, approved}
  Future<ApiReply> register(Map<String, dynamic> form) =>
      _api.send('POST', 'dropshipper-register', auth: false, body: form);

  /// → {valid, seller_name}
  Future<ApiReply> checkSellerCode(String code) => _api.send(
    'GET',
    'seller-team/code/${Uri.encodeComponent(code)}',
    auth: false,
  );

  Future<ApiReply> divisions() =>
      _api.send('GET', 'address/divisions', auth: false);

  Future<ApiReply> districts(int divisionId) =>
      _api.send('GET', 'address/districts/$divisionId', auth: false);

  Future<ApiReply> upazilas(int districtId) =>
      _api.send('GET', 'address/upazilas/$districtId', auth: false);
}
