import '../../common/bangla.dart';

/// A Facebook page connected to ResellerBrain.
class FbPage {
  FbPage.fromJson(Map<String, dynamic> json)
    : id = asNumber(json['id']).toInt(),
      name = '${json['name'] ?? ''}',
      category = '${json['category'] ?? ''}',
      picture = '${json['picture_url'] ?? ''}',
      connected = json['status'] == 'connected';

  final int id;
  final String name;
  final String category;
  final String picture;

  /// False: Facebook took the permission back, e.g. after a new password.
  final bool connected;
}

/// A page to choose from after the Facebook login.
class FbChoice {
  FbChoice.fromJson(Map<String, dynamic> json)
    : id = '${json['page_id'] ?? ''}',
      name = '${json['name'] ?? ''}',
      category = '${json['category'] ?? ''}',
      picture = '${json['picture_url'] ?? ''}',
      canPost = json['can_post'] == true,
      connected = json['already_connected'] == true;

  final String id;
  final String name;
  final String category;
  final String picture;

  /// False: Facebook gave no permission to post on it.
  final bool canPost;
  final bool connected;
}
