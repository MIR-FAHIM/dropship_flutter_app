import 'dart:convert';
import 'dart:typed_data';

import 'package:get/get.dart' hide Response;
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../services/auth_service.dart';
import 'api_manager.dart';
import 'api_url.dart';

/// One API answer. [JsonApi] never throws: no internet is [status] 0.
class ApiReply {
  const ApiReply(this.status, this.body);

  final int status;
  final Map<String, dynamic> body;

  bool get ok =>
      status >= 200 &&
      status < 300 &&
      body['status'] != 'failed' &&
      body['status'] != 'error';

  bool get offline => status == 0;

  dynamic get data => body['data'];

  /// `data` as a map, empty when it is something else.
  Map<String, dynamic> get dataMap => asMap(data);

  String get message => body['message']?.toString() ?? '';

  /// First message of every wrong field: {email: '…'}.
  Map<String, String> get fieldErrors {
    final errors = body['errors'];
    if (errors is! Map) return const {};
    return {
      for (final entry in errors.entries)
        if (_first(entry.value) case final String text) '${entry.key}': text,
    };
  }

  /// The text to show for a failed request.
  String problem(String fallback) {
    if (offline) {
      return 'ইন্টারনেট সংযোগ পাওয়া যায়নি। সংযোগ দেখে আবার চেষ্টা করুন।';
    }
    final fields = fieldErrors;
    if (status == 422 && fields.isNotEmpty) return fields.values.first;
    return message.isEmpty ? fallback : message;
  }

  static String? _first(dynamic value) {
    final text = value is List
        ? (value.isEmpty ? null : value.first)?.toString()
        : value?.toString();
    return text == null || text.isEmpty ? null : text;
  }
}

Map<String, dynamic> asMap(dynamic value) =>
    value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

/// The rows of a list answer, plain or paged (`{data: [...]}`).
List<Map<String, dynamic>> asRows(dynamic value) {
  final rows = value is Map ? value['data'] : value;
  if (rows is! List) return const [];
  return [
    for (final row in rows)
      if (row is Map) Map<String, dynamic>.from(row),
  ];
}

/// A JPG, PNG or WEBP picture to send.
class UploadPicture {
  const UploadPicture(this.bytes, this.type);

  /// Null when [bytes] are not one of the three.
  static UploadPicture? of(Uint8List bytes) {
    bool has(int at, List<int> marks) =>
        bytes.length > at + marks.length &&
        [
          for (var i = 0; i < marks.length; i++) i,
        ].every((i) => bytes[at + i] == marks[i]);
    final type = has(0, const [0xFF, 0xD8, 0xFF])
        ? 'jpeg'
        : has(0, const [0x89, 0x50, 0x4E, 0x47])
        ? 'png'
        : has(0, 'RIFF'.codeUnits) && has(8, 'WEBP'.codeUnits)
        ? 'webp'
        : null;
    return type == null ? null : UploadPicture(bytes, type);
  }

  final Uint8List bytes;

  /// jpeg, png or webp
  final String type;
}

/// JSON requests to the ResellerBrain API, with the same sign-out rules as the
/// website: a rejected token or a blocked account closes the session.
class JsonApi {
  const JsonApi();

  static const _timeout = Duration(seconds: 30);

  /// [auth] false: a public endpoint, sent without the token.
  /// [headers]: for an endpoint with its own keys.
  Future<ApiReply> send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
    bool auth = true,
    Map<String, String>? headers,
    Duration timeout = _timeout,
  }) async {
    final token = auth ? _token : null;
    final request = http.Request(
      method,
      _uri(
        path,
      ).replace(queryParameters: query == null || query.isEmpty ? null : query),
    );
    if (headers != null) request.headers.addAll(headers);
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    return _answer(request, token, timeout);
  }

  /// A form with one picture.
  Future<ApiReply> upload(
    String path, {
    required Map<String, String> fields,
    required String fileField,
    required UploadPicture picture,
  }) {
    final request = http.MultipartRequest('POST', _uri(path))
      ..fields.addAll(fields)
      ..files.add(
        http.MultipartFile.fromBytes(
          fileField,
          picture.bytes,
          filename: 'photo.${picture.type}',
          contentType: MediaType('image', picture.type),
        ),
      );
    // A photo can take long on a slow connection.
    return _answer(request, _token, const Duration(seconds: 120));
  }

  static Uri _uri(String path) => Uri.parse('${ApiClient.baseUrl}api/$path');

  Future<ApiReply> _answer(
    http.BaseRequest request,
    String? token,
    Duration timeout,
  ) async {
    request.headers['Accept'] = 'application/json';
    if (token != null) request.headers['Authorization'] = 'Bearer $token';

    final http.Response response;
    try {
      response = await _run(request).timeout(timeout);
    } catch (_) {
      return const ApiReply(0, {});
    }

    Map<String, dynamic> json;
    try {
      json = asMap(jsonDecode(utf8.decode(response.bodyBytes)));
    } catch (_) {
      json = {};
    }
    final reply = ApiReply(response.statusCode, json);

    if (token != null) {
      await APIManager.endDeadSessionFor(reply.status, json, token);
    }
    return reply;
  }

  Future<http.Response> _run(http.BaseRequest request) async {
    final client = http.Client();
    try {
      return await http.Response.fromStream(await client.send(request));
    } finally {
      client.close();
    }
  }

  static String? get _token {
    if (!Get.isRegistered<AuthService>()) return null;
    final token = Get.find<AuthService>().currentUser.value.token;
    return token == null || token.isEmpty ? null : token;
  }
}
