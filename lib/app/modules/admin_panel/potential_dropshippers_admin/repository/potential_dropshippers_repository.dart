import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../../api_providers/api_manager.dart';
import '../../../../api_providers/api_url.dart';
import '../../../../api_providers/custom_exceptions.dart';

/// Same endpoints as the web's Admin → Potential Dropshippers page.
class PotentialDropshippersRepository {
  /// → {rules, from, to, people}
  Future<Map<String, dynamic>> getPeople(String token) =>
      _send('GET', 'potential-dropshippers', token);

  /// [changes]: status, note, follow_up_on (Y-m-d or null), added.
  Future<Map<String, dynamic>> update(
    int userId,
    Map<String, dynamic> changes,
    String token,
  ) => _send('PATCH', 'potential-dropshippers/$userId', token, body: changes);

  /// Any dropshipper, 2 letters or more → [{id, name, phone}]
  Future<Map<String, dynamic>> searchDropshippers(
    String search,
    String token,
  ) => _send(
    'GET',
    'potential-dropshippers/search',
    token,
    query: {'search': search},
  );

  /// Approved products by name or code → a page of products in `data.data`.
  Future<Map<String, dynamic>> searchProducts(String search, String token) =>
      _send(
        'GET',
        'products/list',
        token,
        query: {
          'search': search,
          'admin_view': '1',
          'is_active': '1',
          'per_page': '12',
        },
      );

  /// Sends a notification that opens Hire Experts.
  Future<Map<String, dynamic>> inviteToMarketing(
    int userId,
    String message,
    String token,
  ) => _send(
    'POST',
    'potential-dropshippers/$userId/invite-marketing',
    token,
    body: {'message': message},
  );

  /// Puts them in the product's campaign → `data.dropshippers`, everyone in it.
  Future<Map<String, dynamic>> addToCampaign(
    int productId,
    int userId,
    String token,
  ) => _send(
    'POST',
    'products/$productId/campaign-dropshippers',
    token,
    body: {
      'user_ids': [userId],
    },
  );

  /// Notifies one campaign row. The server messages everyone in the campaign
  /// when no id is given, so this takes exactly one.
  Future<Map<String, dynamic>> sendCampaign(
    int productId,
    int campaignRowId,
    String token,
  ) => _send(
    'POST',
    'products/$productId/campaign/send',
    token,
    body: {
      'ids': [campaignRowId],
    },
  );

  /// Errors come with a JSON `message`, so the body is returned for every
  /// status code except a dead session.
  Future<Map<String, dynamic>> _send(
    String method,
    String path,
    String token, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
  }) async {
    final request =
        http.Request(
            method,
            Uri.parse(
              '${ApiClient.baseUrl}api/$path',
            ).replace(queryParameters: query),
          )
          ..headers.addAll({
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'remark': 'Agent',
          });
    if (body != null) {
      request
        ..headers['Content-Type'] = 'application/json'
        ..body = jsonEncode(body);
    }
    final http.Response response;
    try {
      response = await request
          .send()
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 30));
    } on SocketException {
      throw FetchDataException('No Internet connection');
    } on http.ClientException catch (error) {
      throw FetchDataException(error.message);
    }
    if (response.statusCode == 401) {
      await APIManager.sessionExpiredHandler?.call();
      throw SessionExpiredException();
    }
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } on FormatException {
      // Not JSON; reported below.
    }
    throw FetchDataException('Request failed (HTTP ${response.statusCode}).');
  }
}
