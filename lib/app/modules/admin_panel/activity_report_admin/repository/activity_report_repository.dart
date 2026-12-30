import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../../api_providers/api_manager.dart';
import '../../../../api_providers/api_url.dart';
import '../../../../api_providers/custom_exceptions.dart';

/// Same endpoints as the web's Admin → Reports and Analytics → Activity.
class ActivityReportRepository {
  /// [period]: day, week or month. [date]: any day in it, "2026-12-30".
  Future<Map<String, dynamic>> getReport(
    String period,
    String date,
    String token,
  ) => _send('GET', '', token, query: {'period': period, 'date': date});

  /// Who did [key]; [userType] narrows it to one kind of people.
  Future<Map<String, dynamic>> getPeople(
    String key,
    String period,
    String date,
    String token, {
    String userType = '',
  }) => _send(
    'GET',
    '/$key/users',
    token,
    query: {
      'period': period,
      'date': date,
      if (userType.isNotEmpty) 'user_type': userType,
    },
  );

  /// Total points of every day, both days included.
  Future<Map<String, dynamic>> getPoints(
    String from,
    String to,
    String token,
  ) => _send('GET', '/points', token, query: {'from': from, 'to': to});

  /// Only admins may do this (403). Past days are counted again too.
  Future<Map<String, dynamic>> savePoints(
    Map<String, int> points,
    String token,
  ) => _send('PUT', '/points', token, body: {'points': points});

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
              '${ApiClient.baseUrl}api/reports/activity$path',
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
          .timeout(const Duration(seconds: 45));
    } on SocketException {
      throw FetchDataException('No Internet connection');
    } on TimeoutException {
      throw FetchDataException('The server took too long to answer.');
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
