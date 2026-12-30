import '../../../../api_providers/json_api.dart';

class SourcingRepository {
  const SourcingRepository([this._api = const JsonApi()]);

  final JsonApi _api;

  static const _path = 'dropshipper/sourcing-requests';

  /// → {requests: a page, counts: {all, open, …}}
  Future<ApiReply> requests({required String status, required int page}) =>
      _api.send(
        'GET',
        _path,
        query: {'status': status, 'page': '$page', 'per_page': '10'},
      );

  Future<ApiReply> submit(Map<String, String> form, UploadPicture photo) => _api
      .upload(_path, fields: form, fileField: 'product_image', picture: photo);

  Future<ApiReply> withdraw(int id) => _api.send('DELETE', '$_path/$id');
}
