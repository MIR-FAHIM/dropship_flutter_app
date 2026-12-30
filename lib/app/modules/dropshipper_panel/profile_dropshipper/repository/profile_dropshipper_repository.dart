import '../../../../api_providers/json_api.dart';

/// The signed-in dropshipper's own profile, same endpoints as the website.
class ProfileDropshipperRepository {
  const ProfileDropshipperRepository([this._api = const JsonApi()]);

  final JsonApi _api;

  Future<ApiReply> profile() => _api.send('GET', 'me/profile');

  Future<ApiReply> saveInfo(Map<String, dynamic> form) =>
      _api.send('PUT', 'me/profile/info', body: form);

  Future<ApiReply> saveContact(Map<String, dynamic> form) =>
      _api.send('PUT', 'me/profile/contact', body: form);

  /// → {seller_code, verified, delivered_orders, orders_left, team_size, …}
  Future<ApiReply> sellerTeam() => _api.send('GET', 'seller-team/summary');

  Future<ApiReply> changePassword(Map<String, dynamic> form) =>
      _api.send('POST', 'users/change-password', body: form);

  Future<ApiReply> paymentMethods() =>
      _api.send('GET', 'paymentmethods/get-payment-methods');

  Future<ApiReply> paymentAccounts(int userId) =>
      _api.send('GET', 'paymentmethods/get-user-bank-accounts/$userId');

  /// Adds an account, or changes the one with [id].
  Future<ApiReply> savePaymentAccount(Map<String, dynamic> form, {int? id}) =>
      id == null
      ? _api.send('POST', 'paymentmethods/add-user-bank-account', body: form)
      : _api.send(
          'PUT',
          'paymentmethods/update-user-bank-account/$id',
          body: form,
        );

  Future<ApiReply> removePaymentAccount(int id) =>
      _api.send('DELETE', 'paymentmethods/delete-user-bank-account/$id');
}
