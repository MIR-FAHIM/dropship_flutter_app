import 'dropshipper_menu.dart';

/// Which panel page something from outside the panel opens: a notification, a
/// push message, or a link to our website. Null when it opens none; only our
/// own pages are ever opened.
class OutsidePage {
  static const _hosts = {'resellerbrain.com', 'www.resellerbrain.com'};

  /// A row of the notifications list.
  static String? ofNotification(Map<String, dynamic> item) {
    final link = '${item['link'] ?? ''}';
    if (RegExp(r'^/app/[\w\-/]+(\?open=\d+)?$').hasMatch(link)) return link;
    // Campaign messages sent before notifications had a link hold the public
    // product address.
    return item['type'] == 'product_campaign'
        ? _publicProduct('${item['subtitle'] ?? ''}')
        : null;
  }

  /// The data of a push message, as the API sends it.
  static String? ofPush(Map<String, dynamic> data) {
    final order = int.tryParse('${data['order_id']}');
    if (data['type'] == 'order_created' && order != null) {
      return DropshipperPaths.order(order);
    }
    final product = int.tryParse('${data['product_id']}');
    if (data['type'] == 'product_campaign' && product != null) {
      return DropshipperPaths.product(product);
    }
    final url = Uri.tryParse('${data['url'] ?? ''}');
    return url == null ? null : ofLink(url);
  }

  /// A full address of our website.
  static String? ofLink(Uri link) {
    if (!link.isScheme('https') || !_hosts.contains(link.host)) return null;
    if (link.path == DropshipperPaths.facebookPages) return _facebook(link);
    final open = link.queryParameters['open'];
    return ofNotification({
          'link': open == null ? link.path : '${link.path}?open=$open',
        }) ??
        _publicProduct(link.path);
  }

  /// Back from the Facebook login: with the key of the pages to choose from, or
  /// with what went wrong.
  static String _facebook(Uri link) {
    for (final name in const ['connect', 'fb_error']) {
      final value = link.queryParameters[name] ?? '';
      if (RegExp(r'^\w{1,64}$').hasMatch(value)) {
        return '${DropshipperPaths.facebookPages}?$name=$value';
      }
    }
    return DropshipperPaths.facebookPages;
  }

  static String? _publicProduct(String text) {
    final id = RegExp(r'/products-detail-home/(\d+)').firstMatch(text)?[1];
    return id == null ? null : DropshipperPaths.product(int.parse(id));
  }
}
