import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../../api_providers/api_manager.dart';
import '../../../../api_providers/api_url.dart';
import '../../../../api_providers/custom_exceptions.dart';

class AppVersionAdminRepository {
  AppVersionAdminRepository(this._manager);

  final APIManager _manager;

  Future<dynamic> list(String token) => _manager.getWithHeader(
    '${ApiClient.baseUrl}api/app-version/list',
    _headers(token),
  );

  Future<Map<String, dynamic>> store(
    Map<String, String> fields,
    String token,
  ) => _post('api/app-version/store', fields, token);

  Future<Map<String, dynamic>> update(
    int id,
    Map<String, String> fields,
    String token,
  ) => _post('api/app-version/update/$id', fields, token);

  Future<Map<String, dynamic>> toggle(int id, String token) =>
      _post('api/app-version/toggle/$id', const {}, token);

  /// Validation errors come back as 422 with a JSON body, which [APIManager]
  /// would drop, so these posts decode the body for any status code.
  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, String> fields,
    String token,
  ) async {
    final http.Response response;
    try {
      response = await http.post(
        Uri.parse('${ApiClient.baseUrl}$path'),
        headers: {..._headers(token), 'remark': 'Agent'},
        body: fields,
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
    throw FetchDataException('Request failed (HTTP ${response.statusCode}).');
  }

  Map<String, String> _headers(String token) => {
    'Authorization': 'Bearer $token',
    'Accept': 'application/json',
  };
}
