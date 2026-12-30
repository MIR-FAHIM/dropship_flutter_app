import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../../api_providers/api_manager.dart';
import '../../../../api_providers/api_url.dart';
import '../../../../api_providers/custom_exceptions.dart';

class OrderAdminRepository {
  OrderAdminRepository(this._manager);

  final APIManager _manager;

  Future<dynamic> getOrders(Map<String, String> filters, String token) {
    final uri = Uri.parse(
      '${ApiClient.baseUrl}api/orders/all/orders',
    ).replace(queryParameters: filters);
    return _manager.getWithHeader(uri.toString(), _headers(token));
  }

  Future<dynamic> getStatusSummary(String token) {
    return _manager.getWithHeader(
      '${ApiClient.baseUrl}api/orders/status-summary',
      _headers(token),
    );
  }

  Future<dynamic> getVendors(String token) {
    return _manager.getWithHeader(
      '${ApiClient.baseUrl}api/vendors/list',
      _headers(token),
    );
  }

  Future<dynamic> getDropshippers(String search, String token) {
    final uri = Uri.parse('${ApiClient.baseUrl}api/users/dropshippers').replace(
      queryParameters: {
        if (search.trim().isNotEmpty) 'search': search.trim(),
        'per_page': '20',
      },
    );
    return _manager.getWithHeader(uri.toString(), _headers(token));
  }

  /// Sends the status change as form fields. Validation failures come back
  /// as HTTP 422 `{status: 'failed', message, errors: {code}}`, which
  /// [APIManager] turns into a body-less exception, so the body is decoded
  /// here for any status code that carries JSON.
  Future<Map<String, dynamic>> updateStatus(
    int orderId,
    Map<String, String> fields,
    String token,
  ) async {
    final http.Response response;
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiClient.baseUrl}api/orders/update/status/$orderId'),
      );
      request.headers.addAll({..._headers(token), 'remark': 'Agent'});
      request.fields.addAll(fields);
      response = await http.Response.fromStream(await request.send());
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
      'Status update failed (HTTP ${response.statusCode}).',
    );
  }

  Map<String, String> _headers(String token) => {
    'Authorization': 'Bearer $token',
    'Accept': 'application/json',
  };
}
