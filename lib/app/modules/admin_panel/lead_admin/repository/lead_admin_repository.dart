import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../../api_providers/api_manager.dart';
import '../../../../api_providers/api_url.dart';
import '../../../../api_providers/custom_exceptions.dart';

/// Lead Manager (`/leads`) and Ecommerce website leads
/// (`/ecommerce-website-leads`), the same endpoints the web admin uses.
///
/// Sends JSON so `null` clears a field (follow-up tag, next call, …) the way
/// the web does, and decodes the body for every status code because
/// validation errors (422) carry the message to show.
class LeadAdminRepository {
  Future<Map<String, dynamic>> getLeads(
    Map<String, String> params,
    String token,
  ) => _send('GET', 'api/leads', token, query: params);

  Future<Map<String, dynamic>> getStats(String token) =>
      _send('GET', 'api/leads/stats', token);

  Future<Map<String, dynamic>> getLead(int id, String token) =>
      _send('GET', 'api/leads/$id', token);

  Future<Map<String, dynamic>> getTags(String token) =>
      _send('GET', 'api/leads/tags', token);

  Future<Map<String, dynamic>> createTag(String name, String token) =>
      _send('POST', 'api/leads/tags', token, body: {'name': name});

  Future<Map<String, dynamic>> createLead(
    Map<String, dynamic> body,
    String token,
  ) => _send('POST', 'api/leads', token, body: body);

  Future<Map<String, dynamic>> updateLead(
    int id,
    Map<String, dynamic> body,
    String token,
  ) => _send('PUT', 'api/leads/$id', token, body: body);

  Future<Map<String, dynamic>> deleteLead(int id, String token) =>
      _send('DELETE', 'api/leads/$id', token);

  /// Logs a call / WhatsApp contact (counts toward "contacted today").
  Future<Map<String, dynamic>> logContact(
    int id,
    String channel,
    String token,
  ) =>
      _send('POST', 'api/leads/$id/contact', token, body: {'channel': channel});

  /// Reactivates the linked dropshipper account (PATCH users/unban/{id}).
  Future<Map<String, dynamic>> activateUser(int userId, String token) =>
      _send('PATCH', 'api/users/unban/$userId', token);

  Future<Map<String, dynamic>> getEcommerceLeads(
    Map<String, String> params,
    String token,
  ) => _send('GET', 'api/ecommerce-website-leads', token, query: params);

  Future<Map<String, dynamic>> updateEcommerceLeadStatus(
    int id,
    Map<String, dynamic> body,
    String token,
  ) => _send(
    'POST',
    'api/ecommerce-website-leads/$id/status',
    token,
    body: body,
  );

  Future<Map<String, dynamic>> _send(
    String method,
    String path,
    String token, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
  }) async {
    var uri = Uri.parse('${ApiClient.baseUrl}$path');
    if (query != null && query.isNotEmpty) {
      uri = uri.replace(queryParameters: query);
    }
    final request = http.Request(method, uri)
      ..headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'remark': 'Agent',
        if (body != null) 'Content-Type': 'application/json',
      });
    if (body != null) request.body = jsonEncode(body);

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
}

/// First validation message from `{message, errors: {field: [msg]}}`.
String apiErrorMessage(Map<String, dynamic> response, [String? fallback]) {
  final errors = response['errors'];
  if (errors is Map) {
    for (final value in errors.values) {
      if (value is List && value.isNotEmpty) return value.first.toString();
      if (value is String && value.isNotEmpty) return value;
    }
  }
  return response['message']?.toString() ?? fallback ?? 'Request failed.';
}
