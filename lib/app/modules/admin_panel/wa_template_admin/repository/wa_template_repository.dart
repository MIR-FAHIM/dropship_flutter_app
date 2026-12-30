import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../../api_providers/api_manager.dart';
import '../../../../api_providers/api_url.dart';
import '../../../../api_providers/custom_exceptions.dart';

/// WhatsApp message templates (`/admin/whatsapp/templates`), the same endpoints
/// the web admin uses, so templates made on the web show up here and the other
/// way round.
///
///   GET    templates            ?audience=lead,dropshipper &active=1 &search=
///   POST   templates            {name, audience, language, body, is_active}
///   PUT    templates/{id}
///   DELETE templates/{id}
///   GET    templates/variables  placeholders, audiences, lead roles
///   POST   templates/render     {template_id | body, target_type, target_id, phone, sample}
///   POST   templates/use        {template_id, target_type, target_id, phone, channel, body}
///   GET    templates/sends      ?target_type=&target_id=&limit=
class WaTemplateRepository {
  static const _base = 'api/admin/whatsapp/templates';

  Future<Map<String, dynamic>> getTemplates(
    Map<String, String> params,
    String token,
  ) => _send('GET', _base, token, query: params);

  Future<Map<String, dynamic>> createTemplate(
    Map<String, dynamic> body,
    String token,
  ) => _send('POST', _base, token, body: body);

  Future<Map<String, dynamic>> updateTemplate(
    int id,
    Map<String, dynamic> body,
    String token,
  ) => _send('PUT', '$_base/$id', token, body: body);

  Future<Map<String, dynamic>> deleteTemplate(int id, String token) =>
      _send('DELETE', '$_base/$id', token);

  Future<Map<String, dynamic>> getVariables(String token) =>
      _send('GET', '$_base/variables', token);

  Future<Map<String, dynamic>> render(
    Map<String, dynamic> body,
    String token,
  ) => _send('POST', '$_base/render', token, body: body);

  Future<Map<String, dynamic>> recordUse(
    Map<String, dynamic> body,
    String token,
  ) => _send('POST', '$_base/use', token, body: body);

  Future<Map<String, dynamic>> getSends(
    Map<String, String> params,
    String token,
  ) => _send('GET', '$_base/sends', token, query: params);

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
