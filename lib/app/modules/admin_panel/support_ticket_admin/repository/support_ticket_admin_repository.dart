import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../../api_providers/api_manager.dart';
import '../../../../api_providers/api_url.dart';
import '../../../../api_providers/custom_exceptions.dart';

/// Same endpoints as the web admin Support Tickets page.
/// Responses use `{success: bool, data, message}` (not `status`).
class SupportTicketAdminRepository {
  SupportTicketAdminRepository(this._manager);

  final APIManager _manager;

  /// GET support-tickets/all — every ticket, newest first, with user.
  Future<dynamic> getAll(String token) => _manager.getWithHeader(
    '${ApiClient.baseUrl}api/support-tickets/all',
    _headers(token),
  );

  /// POST support-tickets/status-change/{id} as form fields, like the web.
  /// Errors come back as HTTP 500 with a JSON `message`, which [APIManager]
  /// would discard, so the body is decoded here.
  Future<Map<String, dynamic>> changeStatus(
    int id, {
    required String status,
    String? adminNote,
    required String token,
  }) async {
    final http.Response response;
    try {
      final request =
          http.MultipartRequest(
              'POST',
              Uri.parse(
                '${ApiClient.baseUrl}api/support-tickets/status-change/$id',
              ),
            )
            ..headers.addAll({..._headers(token), 'remark': 'Agent'})
            ..fields['status'] = status;
      if (adminNote != null && adminNote.isNotEmpty) {
        request.fields['admin_note'] = adminNote;
      }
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
    throw FetchDataException('Request failed (HTTP ${response.statusCode}).');
  }

  Map<String, String> _headers(String token) => {
    'Authorization': 'Bearer $token',
    'Accept': 'application/json',
  };
}
