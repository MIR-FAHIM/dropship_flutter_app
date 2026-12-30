import '../../../../api_providers/json_api.dart';
import '../../../../common/site_links.dart';
import '../../common/bangla.dart';
import '../../products_dropshipper/model/product.dart';
import 'page_design.dart';

/// A dropshipper's own landing page for one product.
class StorePage {
  StorePage.fromJson(this.json)
    : id = asNumber(json['id']).toInt(),
      slug = '${json['slug'] ?? ''}',
      title = '${json['custom_title'] ?? ''}',
      product = Product.fromJson(asMap(json['product'])),
      price = asNumber(json['selling_price']),
      discountPrice = asNumber(json['discount_price']),
      published = json['published_status'] == 'published',
      template = PageDesign.templateOf(json['template_id']);

  /// The page inside the details of [product], or null when there is none.
  static StorePage? of(Product product) {
    final page = asMap(product.json['reseller_product_page']);
    return page['id'] == null
        ? null
        : StorePage.fromJson({...page, 'product': product.json});
  }

  final Map<String, dynamic> json;
  final int id;
  final String slug;
  final String title;
  final Product product;
  final num price;

  /// 0: no discount
  final num discountPrice;
  final bool published;
  final String template;

  int get productId => asNumber(json['product_id'] ?? product.id).toInt();

  /// What customers open.
  String get link => '${SiteLinks.site}/store/product/$slug';

  /// What the server wants with every change of the page.
  Map<String, dynamic> toForm(int userId) => {
    'reseller_id': userId,
    'product_id': productId,
    'selling_price': price,
    'discount_price': discountPrice > 0 ? discountPrice : null,
    'custom_title': json['custom_title'],
    'custom_description': json['custom_description'],
    'delivery_charge': asNumber(json['delivery_charge']),
    'published_status': published ? 'published' : 'draft',
  };
}

/// Typed text as the HTML the page shows.
String textToHtml(String text) {
  final safe = text
      .trim()
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;');
  if (safe.isEmpty) return '';
  return [
    for (final part in safe.split(RegExp(r'\n\s*\n')))
      '<p>${part.trim().replaceAll('\n', '<br>')}</p>',
  ].join();
}
