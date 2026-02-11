class Coupon {
  final String id;
  final String title;
  final String description;
  final String validDate;
  final int receivedCount;
  final int totalCount;
  final String value;
  final String status;

  Coupon({
    required this.id,
    required this.title,
    required this.description,
    required this.validDate,
    required this.receivedCount,
    required this.totalCount,
    required this.value,
    required this.status,
  });
}

class StoreActivity {
  final String id;
  final String title;
  final String description;
  final String validDate;
  final int participants;
  final int conversionRate;
  final String revenueGrowth;
  final String status;

  StoreActivity({
    required this.id,
    required this.title,
    required this.description,
    required this.validDate,
    required this.participants,
    required this.conversionRate,
    required this.revenueGrowth,
    required this.status,
  });
}
