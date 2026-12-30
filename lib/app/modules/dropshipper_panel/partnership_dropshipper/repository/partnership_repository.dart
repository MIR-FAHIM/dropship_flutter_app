import '../../../../api_providers/json_api.dart';

class PartnershipRepository {
  const PartnershipRepository([this._api = const JsonApi()]);

  final JsonApi _api;

  static const _path = 'marketer-client';

  /// A marketer's public code looks like RB-SCALEUP12; an invitation by email
  /// has 48 letters and digits.
  static bool isReferral(String code) => code.toUpperCase().startsWith('RB-');

  /// → the marketer of now, or null
  Future<ApiReply> relationship() => _api.send('GET', '$_path/relationship');

  Future<ApiReply> preview(String code) => isReferral(code)
      ? _api.send('POST', '$_path/referral/preview', body: {'ref_code': code})
      : _api.send('POST', '$_path/invitation/preview', body: {'code': code});

  /// [version]: of the consent text that was shown.
  Future<ApiReply> accept(String code, String version) => _api.send(
    'POST',
    isReferral(code) ? '$_path/referral/accept' : '$_path/invitation/accept',
    body: {
      if (isReferral(code)) 'ref_code': code else 'code': code,
      'consent': true,
      'consent_version': version,
    },
  );

  Future<ApiReply> end(int id) => _api.send('PATCH', '$_path/$id/end');
}
