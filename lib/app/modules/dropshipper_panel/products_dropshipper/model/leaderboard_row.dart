import '../../../../api_providers/json_api.dart';
import '../../common/bangla.dart';
import 'product.dart';

typedef DateRange = Map<String, String>;

/// One product on the leaderboard.
class LeaderboardRow {
  const LeaderboardRow({
    required this.id,
    required this.rank,
    required this.total,
    required this.product,
    required this.share,
    required this.moved,
    required this.isNew,
  });

  final int id;
  final int rank;
  final num total;

  /// Null when the product was deleted.
  final Product? product;

  /// 0 to 1, compared with the first place.
  final double share;

  /// Places gained (+) or lost (-) since the period before, null when unknown.
  final int? moved;
  final bool isNew;

  /// [before]: the list of the period before, null or empty when there is none
  /// to compare with.
  static List<LeaderboardRow> build(
    List<Map<String, dynamic>> items,
    List<Map<String, dynamic>>? before,
  ) {
    final old = {
      for (final (index, item) in (before ?? const []).indexed)
        '${item['product_id']}': asNumber(item['rank'] ?? index + 1).toInt(),
    };
    final top = items
        .map((item) => asNumber(item['total_clicks']))
        .fold<num>(1, (a, b) => a > b ? a : b);
    return [
      for (final (index, item) in items.indexed)
        () {
          final rank = asNumber(item['rank'] ?? index + 1).toInt();
          final total = asNumber(item['total_clicks']);
          final last = old['${item['product_id']}'];
          return LeaderboardRow(
            id: asNumber(item['product_id']).toInt(),
            rank: rank,
            total: total,
            product: item['product'] is Map
                ? Product.fromJson(asMap(item['product']))
                : null,
            share: total / top,
            moved: last == null ? null : last - rank,
            isNew: old.isNotEmpty && last == null,
          );
        }(),
    ];
  }

  /// The same number of days just before [range]. Null for All Time.
  static DateRange? before(DateRange range) {
    final start = DateTime.tryParse('${range['start_date']}T00:00:00Z');
    final end = DateTime.tryParse('${range['end_date']}T00:00:00Z');
    if (start == null || end == null) return null;
    final last = start.subtract(const Duration(days: 1));
    return {
      'start_date': day(last.subtract(end.difference(start))),
      'end_date': day(last),
    };
  }

  static String day(DateTime date) =>
      '${date.year}-${'${date.month}'.padLeft(2, '0')}-'
      '${'${date.day}'.padLeft(2, '0')}';
}
