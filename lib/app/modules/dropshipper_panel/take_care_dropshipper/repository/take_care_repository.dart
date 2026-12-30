import '../../../../api_providers/json_api.dart';

/// Every answer is {case: null | {stage, form_submitted, answers, tasks, …}}.
class TakeCareRepository {
  const TakeCareRepository([this._api = const JsonApi()]);

  final JsonApi _api;

  Future<ApiReply> show() => _api.send('GET', 'me/take-care');

  Future<ApiReply> submitForm(Map<String, dynamic> answers) =>
      _api.send('POST', 'me/take-care/form', body: answers);

  /// facebook_page_links, ecommerce_link or whatsapp_business_done.
  Future<ApiReply> updateTasks(Map<String, dynamic> body) =>
      _api.send('POST', 'me/take-care/tasks', body: body);
}
