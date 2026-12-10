class DashboardAdmin {
  const DashboardAdmin({
    this.productsCount = 0,
    this.totalVendor = 0,
    this.totalAdmin = 0,
    this.totalDropshipper = 0,
    this.customersCount = 0,
    this.activeCarts = 0,
    this.ordersCount = 0,
    this.totalSell = 0,
    this.todaySell = 0,
    this.yesterdaySell = 0,
    this.last7DaysSell = 0,
    this.last7DaysBreakdown = const [],
    this.orders,
    this.dailyBreakdown = const [],
    this.growth,
  });

  factory DashboardAdmin.fromJson(Map<String, dynamic> json) {
    return DashboardAdmin(
      productsCount: _int(json['products_count']),
      totalVendor: _int(json['total_vendor']),
      totalAdmin: _int(json['total_admin']),
      totalDropshipper: _int(json['total_dropshipper']),
      customersCount: _int(json['customers_count']),
      activeCarts: _int(json['active_carts']),
      ordersCount: _int(json['orders_count']),
      totalSell: _double(json['total_sell']),
      todaySell: _double(json['today_sell']),
      yesterdaySell: _double(json['yesterday_sell']),
      last7DaysSell: _double(json['last_7_days_sell']),
      last7DaysBreakdown: _list(
        json['last_7_days_breakdown'],
      ).map(SalesDayAdmin.fromJson).toList(growable: false),
      orders: _map(json['orders']).isEmpty
          ? null
          : DashboardOrdersAdmin.fromJson(_map(json['orders'])),
      dailyBreakdown: _list(
        json['daily_breakdown'],
      ).map(DailyBreakdownAdmin.fromJson).toList(growable: false),
      growth: _map(json['growth']).isEmpty
          ? null
          : DashboardGrowthAdmin.fromJson(_map(json['growth'])),
    );
  }

  final int productsCount;
  final int totalVendor;
  final int totalAdmin;
  final int totalDropshipper;
  final int customersCount;
  final int activeCarts;
  final int ordersCount;
  final double totalSell;
  final double todaySell;
  final double yesterdaySell;
  final double last7DaysSell;
  final List<SalesDayAdmin> last7DaysBreakdown;
  final DashboardOrdersAdmin? orders;
  final List<DailyBreakdownAdmin> dailyBreakdown;
  final DashboardGrowthAdmin? growth;
}

class SalesDayAdmin {
  const SalesDayAdmin({required this.date, required this.total});

  factory SalesDayAdmin.fromJson(Map<String, dynamic> json) => SalesDayAdmin(
    date: json['date']?.toString() ?? '',
    total: _double(json['total']),
  );

  final String date;
  final double total;
}

class DashboardOrdersAdmin {
  const DashboardOrdersAdmin({
    this.totalGross = 0,
    this.totalNet = 0,
    this.cancelledCount = 0,
    this.returnedCount = 0,
    this.statusBreakdown = const [],
  });

  factory DashboardOrdersAdmin.fromJson(Map<String, dynamic> json) =>
      DashboardOrdersAdmin(
        totalGross: _int(json['total_gross']),
        totalNet: _int(json['total_net']),
        cancelledCount: _int(json['cancelled_count']),
        returnedCount: _int(json['returned_count']),
        statusBreakdown: _list(
          json['status_breakdown'],
        ).map(OrderStatusAdmin.fromJson).toList(growable: false),
      );

  final int totalGross;
  final int totalNet;
  final int cancelledCount;
  final int returnedCount;
  final List<OrderStatusAdmin> statusBreakdown;
}

class OrderStatusAdmin {
  const OrderStatusAdmin({
    this.statusId,
    this.name = '',
    this.type = '',
    this.count = 0,
    this.percentOfTotal = 0,
  });

  factory OrderStatusAdmin.fromJson(Map<String, dynamic> json) =>
      OrderStatusAdmin(
        statusId: _nullableInt(json['status_id']),
        name: json['name']?.toString() ?? '',
        type: json['type']?.toString() ?? '',
        count: _int(json['count']),
        percentOfTotal: _double(json['percent_of_total']),
      );

  final int? statusId;
  final String name;
  final String type;
  final int count;
  final double percentOfTotal;
}

class DailyBreakdownAdmin {
  const DailyBreakdownAdmin({
    required this.date,
    this.ordersCount = 0,
    this.ordersCountGross = 0,
    this.cancelledCount = 0,
    this.totalSell = 0,
  });

  factory DailyBreakdownAdmin.fromJson(Map<String, dynamic> json) =>
      DailyBreakdownAdmin(
        date: json['date']?.toString() ?? '',
        ordersCount: _int(json['orders_count']),
        ordersCountGross: _int(json['orders_count_gross']),
        cancelledCount: _int(json['cancelled_count']),
        totalSell: _double(json['total_sell']),
      );

  final String date;
  final int ordersCount;
  final int ordersCountGross;
  final int cancelledCount;
  final double totalSell;
}

class DashboardGrowthAdmin {
  const DashboardGrowthAdmin({this.week, this.month});

  factory DashboardGrowthAdmin.fromJson(Map<String, dynamic> json) =>
      DashboardGrowthAdmin(
        week: _map(json['week']).isEmpty
            ? null
            : GrowthPeriodAdmin.fromJson(_map(json['week'])),
        month: _map(json['month']).isEmpty
            ? null
            : GrowthPeriodAdmin.fromJson(_map(json['month'])),
      );

  final GrowthPeriodAdmin? week;
  final GrowthPeriodAdmin? month;
}

class GrowthPeriodAdmin {
  const GrowthPeriodAdmin({
    this.currentOrders = 0,
    this.previousOrders = 0,
    this.ordersGrowthPercent = 0,
    this.currentSell = 0,
    this.previousSell = 0,
    this.sellGrowthPercent = 0,
    this.note,
  });

  factory GrowthPeriodAdmin.fromJson(Map<String, dynamic> json) =>
      GrowthPeriodAdmin(
        currentOrders: _int(json['current_orders']),
        previousOrders: _int(json['previous_orders']),
        ordersGrowthPercent: _double(json['orders_growth_percent']),
        currentSell: _double(json['current_sell']),
        previousSell: _double(json['previous_sell']),
        sellGrowthPercent: _double(json['sell_growth_percent']),
        note: json['note']?.toString(),
      );

  final int currentOrders;
  final int previousOrders;
  final double ordersGrowthPercent;
  final double currentSell;
  final double previousSell;
  final double sellGrowthPercent;
  final String? note;
}

Map<String, dynamic> _map(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return const {};
}

List<Map<String, dynamic>> _list(dynamic value) {
  if (value is! List) return const [];
  return value.whereType<Map>().map(Map<String, dynamic>.from).toList();
}

int _int(dynamic value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;

int? _nullableInt(dynamic value) => value == null
    ? null
    : (value is num ? value.toInt() : int.tryParse('$value'));

double _double(dynamic value) =>
    value is num ? value.toDouble() : double.tryParse('$value') ?? 0;
