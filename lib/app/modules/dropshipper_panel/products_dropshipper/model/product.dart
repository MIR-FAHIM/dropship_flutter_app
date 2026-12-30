import '../../../../api_providers/json_api.dart';
import '../../common/bangla.dart';

const _files = 'https://apidropship.resellerbrain.com/storage/app/public';

/// Address of an uploaded file ({file_name, external_link}), or null.
String? uploadUrl(dynamic upload) {
  final file = asMap(upload);
  final external = '${file['external_link'] ?? ''}';
  if (external.startsWith(RegExp('https?://'))) return external;
  final name = '${file['file_name'] ?? ''}';
  if (name.isEmpty) return null;
  return name.startsWith(RegExp('https?://'))
      ? name
      : '$_files/${name.replaceFirst(RegExp('^/+'), '')}';
}

/// A product as the lists and the details page show it.
class Product {
  Product.fromJson(this.json)
    : id = asNumber(json['id']).toInt(),
      name = '${json['name'] ?? 'Unnamed product'}',
      sku = '${json['sku'] ?? ''}',
      image = uploadUrl(json['primary_image']),
      category = '${asMap(json['category'])['name'] ?? ''}',
      subCategory = '${asMap(json['sub_category'])['name'] ?? ''}',
      unit = '${json['unit'] ?? ''}',
      district = '${asMap(asMap(json['vendor'])['district'])['name'] ?? ''}',
      stock = num.tryParse('${json['current_stock']}'),
      orderable = json['is_orderable'] != false,
      star = _star(json['star_rating']);

  final Map<String, dynamic> json;
  final int id;
  final String name;
  final String sku;
  final String? image;
  final String category;
  final String subCategory;
  final String unit;
  final String district;

  /// Whose product it is, or null.
  int? get storeId =>
      int.tryParse('${json['vendor_id'] ?? asMap(json['vendor'])['id']}');

  /// Null when the API does not say.
  final num? stock;

  /// False: the vendor is off or the product is not approved.
  final bool orderable;

  /// 5 to 2, and 1 for a low-budget product.
  final int star;

  static int _star(dynamic value) {
    final star = asNumber(value).round();
    return star >= 1 && star <= 5 ? star : 4;
  }

  static const starMeaning = {
    5: 'ফাইভ স্টার — বিশেষ মানের পণ্য, নিশ্চিন্তে বিক্রি করুন',
    4: 'ফোর স্টার — ভালো মানের পণ্য',
    3: 'থ্রি স্টার — দাম অনুযায়ী ভালো, সাজেস্টেড দামে বিক্রি করুন',
    2: 'টু স্টার — নিজ দায়িত্বে বিক্রি করুন, কাস্টমারকে আগে জানান',
    1: 'লো-বাজেটের পণ্য — কাজ করার পরামর্শ দিই না',
  };

  /// What the dropshipper pays: the admin price, or the vendor's price + 5% in
  /// full taka, as the server counts it in an order.
  num get price {
    final admin = asNumber(json['admin_price']);
    if (admin > 0) return admin;
    return (asNumber(json['unit_price']) * 1.05).ceil();
  }

  num? get salePrice {
    final sale = asNumber(json['sale_price']);
    return sale > 0 && sale < price ? sale : null;
  }

  String? get discountLabel {
    final percent = asNumber(json['discount_percent']);
    if (percent > 0) return '${plainNumber(percent)}% OFF';
    final discount = asNumber(json['discount']);
    if (discount > 0 && '${json['discount_type']}'.toLowerCase() == 'percent') {
      return '${plainNumber(discount)}% OFF';
    }
    final sale = salePrice;
    if (sale == null) return null;
    final off = ((price - sale) / price * 100).round();
    return off > 0 ? '$off% OFF' : null;
  }

  num? get maxResellPrice {
    final value = asNumber(json['max_resell_price']);
    return value > 0 ? value : null;
  }

  bool get outOfStock => stock != null && stock! <= 0;

  String get description => plainText('${json['description'] ?? ''}');

  /// Every photo once, the main one first.
  List<String> get images => {
    ?image,
    for (final row in asRows(json['images'])) ?uploadUrl(row['image'] ?? row),
  }.toList();

  List<ProductVideo> get videos {
    final rows =
        asRows(json['videos'])
            .where((v) => (v['status'] ?? 'active') == 'active')
            .map(ProductVideo.fromJson)
            .where((v) => v.url.isNotEmpty)
            .toList()
          ..sort((a, b) {
            if (a.isPrimary != b.isPrimary) return a.isPrimary ? -1 : 1;
            final order = a.order.compareTo(b.order);
            return order != 0 ? order : a.id.compareTo(b.id);
          });
    final old = '${json['video_link'] ?? ''}';
    return rows.isEmpty && old.isNotEmpty
        ? [
            ProductVideo.fromJson({'url': old, 'is_primary': true}),
          ]
        : rows;
  }

  /// Attribute name → its choices, e.g. Color → Red, Blue.
  Map<String, List<ProductVariant>> get variants {
    final groups = <String, List<ProductVariant>>{};
    for (final row in asRows(json['product_attributes'])) {
      final name = '${asMap(row['attribute'])['name'] ?? ''}';
      if (name.isEmpty) continue;
      (groups[name] ??= []).add(ProductVariant.fromJson(row));
    }
    return groups;
  }

  /// Slug of the landing page they made for this product, or null.
  String? get pageSlug {
    final slug = '${asMap(json['reseller_product_page'])['slug'] ?? ''}';
    return slug.isEmpty ? null : slug;
  }
}

/// 12.0 → 12
String plainNumber(num value) =>
    value == value.roundToDouble() ? '${value.round()}' : '$value';

/// ৳1,250 or ৳1,250.5
String taka(num value) {
  if (value < 0) return '−${taka(-value)}';
  final all = (value * 100).round();
  final whole = all ~/ 100;
  final paisa = all % 100;
  if (paisa == 0) return '৳${groupDigits(whole)}';
  final rest = '$paisa'.padLeft(2, '0').replaceFirst(RegExp(r'0$'), '');
  return '৳${groupDigits(whole)}.$rest';
}

class ProductVariant {
  ProductVariant.fromJson(Map<String, dynamic> json)
    : id = asNumber(json['id']).toInt(),
      label = '${asMap(json['value'])['value'] ?? ''}',
      color = _color('${asMap(json['value'])['color_code'] ?? ''}'),
      stock = asNumber(json['stock'] ?? 1);

  final int id;
  final String label;

  /// 0xFFRRGGBB, or null when it is not a colour.
  final int? color;
  final num stock;

  static int? _color(String code) {
    final hex = RegExp(r'^#?([0-9a-fA-F]{6})$').firstMatch(code.trim())?[1];
    return hex == null ? null : 0xFF000000 | int.parse(hex, radix: 16);
  }
}

class ProductVideo {
  ProductVideo.fromJson(Map<String, dynamic> json)
    : id = asNumber(json['id']).toInt(),
      title = '${json['title'] ?? ''}',
      isFile = json['type'] == 'upload',
      url =
          (json['type'] == 'upload' ? uploadUrl(json['upload']) : null) ??
          '${json['video_url'] ?? json['url'] ?? ''}',
      poster =
          uploadUrl(json['thumbnail']) ??
          (json['thumbnail_url'] as Object?)?.toString(),
      provider = '${json['provider'] ?? json['type'] ?? 'other'}',
      variant = '${asMap(json['attribute_value'])['value'] ?? ''}',
      isPrimary = json['is_primary'] == true || json['is_primary'] == 1,
      order = asNumber(json['sort_order']);

  final int id;
  final String title;

  /// Uploaded to us, so it can be saved to the phone. Others are links.
  final bool isFile;
  final String url;
  final String? poster;
  final String provider;
  final String variant;
  final bool isPrimary;
  final num order;

  static const _names = {
    'youtube': 'YouTube',
    'facebook': 'Facebook',
    'tiktok': 'TikTok',
    'instagram': 'Instagram',
    'vimeo': 'Vimeo',
    'drive': 'Google Drive',
  };

  String get source => _names[provider] ?? (isFile ? 'ভিডিও ফাইল' : 'লিংক');
}

/// HTML from the admin's editor as text to read, copy and paste into a post.
String plainText(String html) {
  if (!RegExp('<[a-zA-Z/!]|&[a-zA-Z#]').hasMatch(html)) return html.trim();
  RegExp tag(String pattern) =>
      RegExp(pattern, caseSensitive: false, dotAll: true);
  final text = html
      .replaceAll(tag(r'<(script|style)\b.*?</\1>'), '')
      .replaceAll(tag(r'\s*\n\s*'), ' ')
      .replaceAll(tag(r'<br\s*/?>'), '\n')
      .replaceAll(tag(r'</(p|h[1-6]|ul|ol|table)>'), '\n\n')
      .replaceAll(tag(r'</(div|tr|li)>'), '\n')
      .replaceAll(tag(r'<li\b[^>]*>'), '• ')
      .replaceAll(tag(r'<[a-z/!][^>]*>'), '')
      .replaceAllMapped(tag('&(#x?[0-9a-f]+|[a-z]+);'), _entity);
  return text
      .split('\n')
      .map((line) => line.trim())
      .join('\n')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();
}

String _entity(Match match) {
  final name = match[1]!.toLowerCase();
  if (name.startsWith('#')) {
    final code = name.startsWith('#x')
        ? int.tryParse(name.substring(2), radix: 16)
        : int.tryParse(name.substring(1));
    return code == null || code > 0x10FFFF
        ? match[0]!
        : String.fromCharCode(code);
  }
  return const {
        'nbsp': ' ',
        'amp': '&',
        'lt': '<',
        'gt': '>',
        'quot': '"',
        'apos': "'",
        'ndash': '–',
        'mdash': '—',
        'hellip': '…',
        'bull': '•',
        'lsquo': '‘',
        'rsquo': '’',
        'ldquo': '“',
        'rdquo': '”',
        'deg': '°',
        'times': '×',
      }[name] ??
      match[0]!;
}
