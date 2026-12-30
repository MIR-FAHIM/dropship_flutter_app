import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../../api_providers/api_manager.dart';
import '../../../../api_providers/api_url.dart';
import '../../../../api_providers/custom_exceptions.dart';

class DropshipperAdminRepository {
  DropshipperAdminRepository(this._manager);

  final APIManager _manager;

  /// GET api/users/dropshippers — same params as the web page:
  /// page, per_page, search (+ q), inactive=1.
  Future<dynamic> getDropshippers(
    int page,
    String token, {
    String search = '',
    bool inactiveOnly = false,
    int perPage = 20,
  }) {
    final query = search.trim();
    final uri = Uri.parse('${ApiClient.baseUrl}api/users/dropshippers').replace(
      queryParameters: {
        'page': '$page',
        'per_page': '$perPage',
        if (query.isNotEmpty) 'search': query,
        if (query.isNotEmpty) 'q': query,
        if (inactiveOnly) 'inactive': '1',
      },
    );
    return _manager.getWithHeader(uri.toString(), _headers(token));
  }

  /// GET api/reports/today-tasks — the dashboard's open tasks; the row
  /// `new_dropshippers` counts the accounts that wait for activation.
  Future<dynamic> getTodayTasks(String token) => _manager.getWithHeader(
    '${ApiClient.baseUrl}api/reports/today-tasks',
    _headers(token),
  );

  /// PATCH api/users/ban/{id} or api/users/unban/{id}, as the web page does.
  /// Failures (403 for missing `accounts` permission, 404) carry a JSON body
  /// that [APIManager] would discard, so the body is decoded here.
  Future<Map<String, dynamic>> setBanned(
    int userId, {
    required bool banned,
    required String token,
  }) async {
    final path = banned ? 'ban' : 'unban';
    final http.Response response;
    try {
      response = await http.patch(
        Uri.parse('${ApiClient.baseUrl}api/users/$path/$userId'),
        headers: {..._headers(token), 'remark': 'Agent'},
      );
    } on SocketException {
      throw FetchDataException('No Internet connection');
    } on http.ClientException catch (error) {
      throw FetchDataException(error.message);
    }
    if (await APIManager.endDeadSession(response, token)) {
      throw SessionExpiredException();
    }
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } on FormatException {
      // Not JSON; reported below.
    }
    throw FetchDataException(
      'Status change failed (HTTP ${response.statusCode}).',
    );
  }

  Map<String, String> _headers(String token) => {
    'Authorization': 'Bearer $token',
    'Accept': 'application/json',
  };
}
