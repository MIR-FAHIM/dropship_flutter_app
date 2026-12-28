import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../../api_providers/api_manager.dart';
import '../../../../api_providers/api_url.dart';
import '../../../../api_providers/custom_exceptions.dart';

/// Same endpoints as the web's Support → Login Help tab. Both are open to
/// admins only, not to product managers.
class LoginHelpRepository {
  /// GET support-tickets/login-help?days= → {total, not_messaged, people}
  Future<Map<String, dynamic>> getWaiting(int days, String token) => _send(
    http.Request(
      'GET',
      Uri.parse('${ApiClient.baseUrl}api/support-tickets/login-help?days=$days'),
    ),
    token,
  );

  /// POST users/{id}/reset-password. The server signs the dropshipper out of
  /// all devices and writes who did it to the password log.
  Future<Map<String, dynamic>> resetPassword(
    int userId, {
    required String password,
    required String confirmation,
    required String note,
    required String token,
  }) => _send(
    http.Request(
        'POST',
        Uri.parse('${ApiClient.baseUrl}api/users/$userId/reset-password'),
      )
      ..headers['Content-Type'] = 'application/json'
      ..body = jsonEncode({
        'password': password,
        'password_confirmation': confirmation,
        if (note.isNotEmpty) 'note': note,
      }),
    token,
  );

  /// Errors come with a JSON `message` (and `errors` per field), so the body is
  /// returned for every status code except a dead session.
  Future<Map<String, dynamic>> _send(http.Request request, String token) async {
    request.headers.addAll({
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
      'remark': 'Agent',
    });
    final http.Response response;
    try {
      response = await http.Response.fromStream(
        await request.send().timeout(const Duration(seconds: 30)),
      );
    } on SocketException {
      throw FetchDataException('No Internet connection');
    } on http.ClientException catch (error) {
      throw FetchDataException(error.message);
    }
    if (response.statusCode == 401) {
      await APIManager.sessionExpiredHandler?.call();
      throw SessionExpiredException();
    }
    if (response.statusCode == 403) {
      return {'status': 'failed', 'message': 'Only full admins can use Login Help.'};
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
