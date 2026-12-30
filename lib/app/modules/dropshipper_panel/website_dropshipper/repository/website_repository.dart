import '../../../../api_providers/json_api.dart';
import '../model/partner_store.dart';

class WebsiteRepository {
  const WebsiteRepository([this._api = const JsonApi()]);

  final JsonApi _api;

  /// → {has_store, store}
  Future<ApiReply> store() => _api.send('GET', 'partner/store');

  /// Makes the store and its keys the first time.
  Future<ApiReply> save(Map<String, dynamic> form) =>
      _api.send('POST', 'partner/store/save', body: form);

  /// The old secret stops working at once.
  Future<ApiReply> newSecret() =>
      _api.send('POST', 'partner/store/regenerate-secret');

  /// Our server calls their website. It knows the store by its keys, not by
  /// the login.
  Future<ApiReply> testWebhook(PartnerStore store) => _api.send(
    'POST',
    'partner/v1/webhook/test',
    auth: false,
    headers: {'X-RB-API-KEY': store.key, 'X-RB-API-SECRET': store.secret},
  );

  /// Someone wants a website, or asks about it ([question]).
  Future<ApiReply> sendLead([String? question]) => _api.send(
    'POST',
    'ecommerce-website-leads',
    body: question == null
        ? {'lead_type': 'interested_later'}
        : {'lead_type': 'question', 'message': question},
  );
}
