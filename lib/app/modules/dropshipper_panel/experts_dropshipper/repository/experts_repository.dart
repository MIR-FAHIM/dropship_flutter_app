import '../../../../api_providers/json_api.dart';

class ExpertsRepository {
  const ExpertsRepository([this._api = const JsonApi()]);

  final JsonApi _api;

  static const _path = 'dropshipper/freelance';

  /// → {services}
  Future<ApiReply> services({required String skill, required String search}) =>
      _api.send(
        'GET',
        '$_path/services',
        query: {
          if (skill.isNotEmpty) 'skill': skill,
          if (search.isNotEmpty) 'search': search,
        },
      );

  /// → {experts}
  Future<ApiReply> experts() => _api.send('GET', '$_path/experts');

  /// With the screenshots.
  Future<ApiReply> expert(int id) => _api.send('GET', '$_path/experts/$id');

  /// → {products}, at most 20
  Future<ApiReply> products(String search) => _api.send(
    'GET',
    '$_path/products',
    query: {if (search.isNotEmpty) 'search': search},
  );

  /// → {requests: a page}
  Future<ApiReply> sourcingRequests() => _api.send(
    'GET',
    'dropshipper/sourcing-requests',
    query: {'status': 'all', 'per_page': '50'},
  );

  Future<ApiReply> request(Map<String, dynamic> form) =>
      _api.send('POST', '$_path/hires', body: form);

  /// → {hires: a page, counts}
  Future<ApiReply> hires({required String status, required int page}) =>
      _api.send(
        'GET',
        '$_path/hires',
        query: {'status': status, 'page': '$page', 'per_page': '30'},
      );

  Future<ApiReply> hire(int id) => _api.send('GET', '$_path/hires/$id');

  /// [action]: complete, review, cancel, updates, price or money. → the job
  Future<ApiReply> act(int id, String action, Map<String, dynamic> body) =>
      _api.send('POST', '$_path/hires/$id/$action', body: body);
}
