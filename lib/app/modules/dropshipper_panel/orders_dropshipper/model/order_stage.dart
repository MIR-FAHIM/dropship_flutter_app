/// The courier-style sections of the order list. The keys are the API's
/// (order "journey" = "section.stage").
class OrderSection {
  const OrderSection(this.key, this.label, this.stages);

  final String key;
  final String label;
  final Map<String, String> stages;

  /// Name of the count of the whole section.
  String get totalLabel => switch (key) {
    'delivered' => 'Total Delivery',
    'returned' => 'Total Returned',
    _ => 'Total',
  };

  static const all = [
    OrderSection('', 'All', {}),
    OrderSection('new', 'New', {
      'pending': 'Pending',
      'assigned_to_vendor': 'Assigned to Vendor',
      'ready_for_pickup': 'Ready for Pickup',
      'pickup_failed': 'Pickup Failed',
    }),
    OrderSection('active', 'Active', {
      'at_sorting': 'At Sorting',
      'in_transit': 'In Transit',
      'at_delivery_hub': 'At Delivery Hub',
      'assigned_for_delivery': 'Assigned for Delivery',
      'on_hold': 'Delivery on Hold',
    }),
    OrderSection('delivered', 'Delivered', {
      'delivered': 'Delivered',
      'partial': 'Partial Delivery',
      'exchanged': 'Exchanged',
    }),
    OrderSection('returning', 'Returning', {
      'at_sorting': 'At Sorting',
      'in_transit': 'In Transit',
    }),
    OrderSection('returned', 'Returned', {
      'returned': 'Returned',
      'paid_return': 'Paid Return',
    }),
    OrderSection('closed', 'Cancelled & Lost', {
      'cancelled': 'Cancelled',
      'lost': 'Lost / Damaged',
    }),
  ];

  /// "active.at_delivery_hub" → "At Delivery Hub", or empty.
  static String stageLabel(String journey) {
    final parts = journey.split('.');
    if (parts.length != 2) return '';
    for (final section in all) {
      if (section.key == parts[0]) return section.stages[parts[1]] ?? '';
    }
    return '';
  }
}

/// Order statuses by id, in the order of the website's filter.
const orderStatuses = {
  1: 'Pending',
  2: 'Assigned To Vendor',
  3: 'Vendor Is Ready',
  4: 'Shipped',
  5: 'Out for Delivery',
  6: 'Delivered',
  13: 'Partially Delivered',
  9: 'Completed',
  10: 'Carrybee Paid',
  12: 'Return in Transit',
  8: 'Returned',
  7: 'Cancelled',
  11: 'Lost / Damaged',
};
