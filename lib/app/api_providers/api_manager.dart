import 'dart:convert';
import 'dart:io';

import 'package:get/get.dart' hide Response;
import 'package:http/http.dart' as http;

import '../services/auth_service.dart';
import 'custom_exceptions.dart';

class APIManager {
  /// App-wide hook run when an authenticated request is rejected because the
  /// token is invalid or expired. Set once in `main.dart`; the handler itself
  /// makes sure it only acts once when several requests fail together.
  static Future<void> Function()? sessionExpiredHandler;

  /// Same, for an account that an admin has blocked.
  static Future<void> Function()? blockedAccountHandler;

  static bool isBlockedAccount(int status, dynamic data) =>
      status == 403 &&
      data is Map &&
      '${data['message']}'.toLowerCase().contains(
        'your account is deactivated or banned',
      );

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

  /// Signs the user out when the API says that [token] is dead or that its
  /// account is blocked. True when it said so. An answer to an older login never
  /// closes the one that is open now.
  static Future<bool> endDeadSession(http.Response response, String token) {
    dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      // Not JSON: the status code alone decides.
    }
    return endDeadSessionFor(response.statusCode, body, token);
  }

  static Future<bool> endDeadSessionFor(
    int status,
    dynamic body,
    String token,
  ) async {
    final blocked = isBlockedAccount(status, body);
    if (!blocked && status != 401 && !isInvalidTokenBody(body)) return false;
    if (_isCurrent(token)) {
      try {
        await (blocked ? blockedAccountHandler : sessionExpiredHandler)?.call();
      } catch (_) {
        // Logging out must never turn a failed request into a crash.
      }
    }
    return true;
  }

  static bool _isCurrent(String token) =>
      !Get.isRegistered<AuthService>() ||
      Get.find<AuthService>().currentUser.value.token == token;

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
    final token = _bearerToken(headers);
    if (token != null && await endDeadSession(response, token)) {
      throw SessionExpiredException();
    }

    final data = _response(response);
    if (token == null && checkInvalidToken && isInvalidTokenBody(data)) {
      try {
        await sessionExpiredHandler?.call();
      } catch (_) {}
      throw SessionExpiredException();
    }
    return data;
  }

  static String? _bearerToken(Map<String, String>? headers) {
    if (headers == null) return null;
    for (final entry in headers.entries) {
      if (entry.key.toLowerCase() != 'authorization') continue;
      final value = entry.value.trim();
      if (!value.toLowerCase().startsWith('bearer ')) return null;
      final token = value.substring(7).trim();
      return token.isEmpty || token == 'null' ? null : token;
    }
    return null;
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
