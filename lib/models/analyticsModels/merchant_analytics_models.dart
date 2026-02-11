// 1. Dashboard Overview Model
class AnalyticsDashboard {
  final int id;
  final int shopId;
  final String date;
  final int orderCount;
  final double orderAmount;
  final int customerCount;
  final double avgOrderValue;
  final int serviceCount;
  final int refundCount;
  final double refundAmount;

  AnalyticsDashboard({
    required this.id,
    required this.shopId,
    required this.date,
    required this.orderCount,
    required this.orderAmount,
    required this.customerCount,
    required this.avgOrderValue,
    required this.serviceCount,
    required this.refundCount,
    required this.refundAmount,
  });

  factory AnalyticsDashboard.fromJson(Map<String, dynamic> json) {
    return AnalyticsDashboard(
      id: json['id'] ?? 0,
      shopId: json['shop_id'] ?? 0,
      date: json['date'] ?? '',
      orderCount: json['order_count'] ?? 0,
      orderAmount: (json['order_amount'] as num?)?.toDouble() ?? 0.0,
      customerCount: json['customer_count'] ?? 0,
      avgOrderValue: (json['avg_order_value'] as num?)?.toDouble() ?? 0.0,
      serviceCount: json['service_count'] ?? 0,
      refundCount: json['refund_count'] ?? 0,
      refundAmount: (json['refund_amount'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

// 2. Service Distribution Model
class ServiceDistribution {
  final String category;
  final int count;
  final double percentage;

  ServiceDistribution({
    required this.category,
    required this.count,
    required this.percentage,
  });

  factory ServiceDistribution.fromJson(Map<String, dynamic> json) {
    return ServiceDistribution(
      category: json['category'] ?? '',
      count: json['count'] ?? 0,
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

// 3. Order Report Item
class OrderReportItem {
  final String date;
  final int totalOrders;
  final double totalIncome;

  OrderReportItem({
    required this.date,
    required this.totalOrders,
    required this.totalIncome,
  });

  factory OrderReportItem.fromJson(Map<String, dynamic> json) {
    return OrderReportItem(
      date: json['date'] ?? '',
      totalOrders: json['total_orders'] ?? 0,
      totalIncome: (json['total_income'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

// Wrapper for Order Report List
class OrderReportData {
  final List<OrderReportItem> list;
  final int total;
  final int page;
  final int pageSize;

  OrderReportData({
    required this.list,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  factory OrderReportData.fromJson(Map<String, dynamic> json) {
    var rawList = json['list'] as List? ?? [];
    return OrderReportData(
      list: rawList.map((e) => OrderReportItem.fromJson(e)).toList(),
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      pageSize: json['page_size'] ?? 20,
    );
  }
}

// 4. Staff Performance Model
class StaffPerformance {
  final int staffId;
  final String staffName;
  final int serviceCount;
  final double totalSales;
  final double rating;

  StaffPerformance({
    required this.staffId,
    required this.staffName,
    required this.serviceCount,
    required this.totalSales,
    required this.rating,
  });

  factory StaffPerformance.fromJson(Map<String, dynamic> json) {
    return StaffPerformance(
      staffId: json['staff_id'] ?? 0,
      staffName: json['staff_name'] ?? '',
      serviceCount: json['service_count'] ?? 0,
      totalSales: (json['total_sales'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

// 5. Top Service (Sales Ranking)
class TopService {
  final int serviceId;
  final String serviceName;
  final int soldCount;
  final double revenue;

  TopService({
    required this.serviceId,
    required this.serviceName,
    required this.soldCount,
    required this.revenue,
  });

  factory TopService.fromJson(Map<String, dynamic> json) {
    return TopService(
      serviceId: json['service_id'] ?? 0,
      serviceName: json['service_name'] ?? '',
      soldCount: json['sold_count'] ?? 0,
      revenue: (json['revenue'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

// 6. Trend Analysis Data
class TrendData {
  final String period; // Date string or Week/Month label
  final double income;
  final int orderCount;

  TrendData({
    required this.period,
    required this.income,
    required this.orderCount,
  });

  factory TrendData.fromJson(Map<String, dynamic> json) {
    return TrendData(
      period: json['period'] ?? '',
      income: (json['income'] as num?)?.toDouble() ?? 0.0,
      orderCount: json['order_count'] ?? 0,
    );
  }
}

// 7. Refund Statistics
class RefundStats {
  final int totalRefunds;
  final double totalAmount;
  final List<Map<String, dynamic>> reasons; // Simple list of reason counts

  RefundStats({
    required this.totalRefunds,
    required this.totalAmount,
    required this.reasons,
  });

  factory RefundStats.fromJson(Map<String, dynamic> json) {
    return RefundStats(
      totalRefunds: json['total_refunds'] ?? 0,
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      reasons: List<Map<String, dynamic>>.from(json['reasons'] ?? []),
    );
  }
}
