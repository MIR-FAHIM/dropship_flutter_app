import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'custom_exceptions.dart';

class APIManager {
  APIManager({Future<void> Function()? onInvalidToken})
    : _onInvalidToken = onInvalidToken;

  final Future<void> Function()? _onInvalidToken;

  /// App-wide hook run when an authenticated request is rejected because the
  /// token is invalid or expired. Set once in `main.dart`; the handler itself
  /// makes sure it only acts once when several requests fail together.
  static Future<void> Function()? sessionExpiredHandler;

  static const _invalidTokenMessages = {
    'unauthenticated',
    'unauthorized',
    'invalid token',
    'token invalid',
    'token expired',
    'invalid or expired api token',
    'invalid or expired token',
    'token user not found',
    'api token missing',
    'not authenticated',
  };

  /// True when [data] is an API body whose message says the token is bad.
  static bool isInvalidTokenBody(dynamic data) {
    if (data is! Map) return false;
    final raw = data['message'];
    if (raw is! String) return false;
    final message = raw.trim().toLowerCase().replaceAll(RegExp(r'[.!]+$'), '');
    return _invalidTokenMessages.contains(message);
  }

  Future<dynamic> postAPICallWithHeader(
    String url,
    dynamic param,
    Map<String, String> headerData,
  ) {
    return _send(
      () => http.post(Uri.parse(url), body: param, headers: headerData),
      headers: headerData,
      checkInvalidToken: true,
    );
  }

  Future<dynamic> postAPICallHeader(
    String url,
    Map<String, String> headerData,
  ) {
    return _send(
      () => http.post(
        Uri.parse(url),
        headers: {...headerData, 'remark': 'Agent'},
      ),
      headers: headerData,
      checkInvalidToken: true,
    );
  }

  Future<dynamic> postAPICallWithOutHeader(String url) {
    return _send(() => http.post(Uri.parse(url), headers: {'remark': 'Agent'}));
  }

  Future<dynamic> postAPICall(String url, Map param) {
    return _send(
      () =>
          http.post(Uri.parse(url), body: param, headers: {'remark': 'Agent'}),
      checkInvalidToken: true,
    );
  }

  Future<dynamic> multipartPostAPI(
    String url,
    Map<String, String> param,
    List images,
    String imageName,
    Map<String, String> headerData,
  ) {
    return _send(() async {
      final request = http.MultipartRequest('POST', Uri.parse(url));
      request.fields.addAll(param);
      request.headers.addAll({...headerData, 'remark': 'Agent'});

      for (final image in images) {
        final path = image.path as String;
        final filename = path.split(RegExp(r'[/\\]')).last;
        request.files.add(
          http.MultipartFile(
            imageName,
            http.ByteStream(image.openRead()),
            await image.length(),
            filename: filename,
          ),
        );
      }

      return http.Response.fromStream(await request.send());
    }, headers: headerData);
  }

  Future<dynamic> postAPICallWithEncoded(
    String url,
    Map param,
    Map<String, String> headerData,
  ) {
    return _send(
      () => http.post(
        Uri.parse(url),
        body: jsonEncode(param),
        headers: {...headerData, 'remark': 'Merchant'},
      ),
      headers: headerData,
    );
  }

  Future<dynamic> postJson(String url, Map<String, dynamic> param) {
    return _send(
      () => http.post(
        Uri.parse(url),
        body: jsonEncode(param),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
  }

  Future<dynamic> get(String url) {
    return _send(() => http.get(Uri.parse(url), headers: {'remark': 'Agent'}));
  }

  Future<dynamic> getWithHeader(String url, Map<String, String> headerData) {
    return _send(
      () =>
          http.get(Uri.parse(url), headers: {...headerData, 'remark': 'Agent'}),
      headers: headerData,
    );
  }

  Future<dynamic> _send(
    Future<http.Response> Function() request, {
    Map<String, String>? headers,
    bool checkInvalidToken = false,
  }) async {
    final http.Response response;
    try {
      response = await request();
    } on SocketException {
      throw FetchDataException('No Internet connection');
    } on http.ClientException catch (error) {
      throw FetchDataException(error.message);
    }

    // Only requests that carried a token can mean "your session is dead";
    // a 401 from the login endpoint is just a wrong password.
    final authenticated = _hasBearerToken(headers);
    if (authenticated && response.statusCode == 401) {
      await _expireSession();
      throw SessionExpiredException();
    }
    if (authenticated && response.statusCode != 200) {
      // Some endpoints report a dead token with another status code.
      dynamic body;
      try {
        body = jsonDecode(response.body);
      } catch (_) {}
      if (isInvalidTokenBody(body)) {
        await _expireSession();
        throw SessionExpiredException();
      }
    }

    final data = _response(response);
    if ((authenticated || checkInvalidToken) && isInvalidTokenBody(data)) {
      await _expireSession();
      throw SessionExpiredException();
    }
    return data;
  }

  Future<void> _expireSession() async {
    try {
      await (_onInvalidToken ?? sessionExpiredHandler)?.call();
    } catch (_) {
      // Logging out must never turn a failed request into a crash.
    }
  }

  static bool _hasBearerToken(Map<String, String>? headers) {
    if (headers == null) return false;
    for (final entry in headers.entries) {
      if (entry.key.toLowerCase() != 'authorization') continue;
      final value = entry.value.trim();
      if (!value.toLowerCase().startsWith('bearer ')) return false;
      final token = value.substring(7).trim();
      return token.isNotEmpty && token != 'null';
    }
    return false;
  }

  dynamic _response(http.Response response) {
    switch (response.statusCode) {
      case 200:
      case 401:
      case 404:
        return jsonDecode(response.body);
      case 400:
        throw BadRequestException(response.body);
      case 403:
      case 500:
        throw UnauthorisedException(response.body);
      default:
        throw FetchDataException(
          'Error occurred while communicating with Server with StatusCode: '
          '${response.statusCode}',
        );
    }
  }
}
