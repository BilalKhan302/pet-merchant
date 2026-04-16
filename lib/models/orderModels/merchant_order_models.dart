enum OrderStatus {
  pending, // 0- Waiting for acceptance (Custom/Assumption)
  accepted, // 1- Order accepted
  inService, // 2- In service
  completed, // 3- Completed
  settled, // 4- Settlement completed
  cancelled, // 5- Cancelled
  none, // 6- None/All filter
}

enum ServiceType { all, shampoo, beauty, foster, training, medical, doorToDoor }

enum TimeFilter { all, today, yesterday, past7, past30, custom }

class MerchantOrder {
  final int id;
  final String orderNo;
  final int customerId;
  final int serviceId;
  final int servicePackageId;
  final int staffId;
  final double totalAmount;
  final double paidAmount;
  final int paymentStatus;
  final int orderStatus;
  final String serviceDate;
  final String serviceTime;
  final String petInfo;
  final String customerRemark;
  final String merchantRemark;
  final int productId;
  final String contactName;
  final String contactPhone;
  final String sourceType;
  final int quantity;
  final String remark;
  final double actualAmount;
  final String createdAt;
  final String updatedAt;
  final int shopId;
  final int userId;

  MerchantOrder({
    required this.id,
    required this.orderNo,
    required this.customerId,
    this.serviceId = 0,
    this.servicePackageId = 0,
    this.staffId = 0,
    required this.totalAmount,
    required this.paidAmount,
    required this.paymentStatus,
    required this.orderStatus,
    required this.serviceDate,
    required this.serviceTime,
    required this.petInfo,
    required this.customerRemark,
    required this.merchantRemark,
    required this.productId,
    required this.contactName,
    required this.contactPhone,
    required this.sourceType,
    required this.quantity,
    required this.remark,
    required this.actualAmount,
    required this.createdAt,
    required this.updatedAt,
    required this.shopId,
    required this.userId,
  });

  factory MerchantOrder.fromJson(Map<String, dynamic> json) {
    return MerchantOrder(
      id: json['id'] ?? 0,
      orderNo: json['order_no'] ?? '',
      customerId: json['customer_id'] ?? 0,
      serviceId: json['service_id'] ?? 0,
      servicePackageId: json['service_package_id'] ?? 0,
      staffId: json['staff_id'] ?? 0,
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      paidAmount: (json['paid_amount'] as num?)?.toDouble() ?? 0.0,
      paymentStatus: json['payment_status'] ?? 0,
      orderStatus: json['status'] ?? json['order_status'] ?? 0,
      serviceDate: json['service_date'] ?? '',
      serviceTime: json['service_time'] ?? '',
      petInfo: json['pet_info'] is Map
          ? json['pet_info'].toString()
          : (json['pet_info'] ?? ''),
      customerRemark: json['customer_remark'] ?? '',
      merchantRemark: json['merchant_remark'] ?? '',
      productId: json['product_id'] ?? 0,
      contactName: json['contact_name'] ?? '',
      contactPhone: json['contact_phone'] ?? '',
      sourceType: json['source_type'] ?? '',
      quantity: json['quantity'] ?? 1,
      remark: json['remark'] ?? '',
      actualAmount: (json['actual_amount'] as num?)?.toDouble() ?? 0.0,
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      shopId: json['shop_id'] ?? json['business_id'] ?? 0,
      userId: json['user_id'] ?? 0,
    );
  }

  // Helper for optimistic updates
  MerchantOrder copyWith({
    int? orderStatus,
    String? merchantRemark,
    // Add other fields if needed
  }) {
    return MerchantOrder(
      id: id,
      orderNo: orderNo,
      customerId: customerId,
      serviceId: serviceId,
      servicePackageId: servicePackageId,
      staffId: staffId,
      totalAmount: totalAmount,
      paidAmount: paidAmount,
      paymentStatus: paymentStatus,
      orderStatus: orderStatus ?? this.orderStatus,
      serviceDate: serviceDate,
      serviceTime: serviceTime,
      petInfo: petInfo,
      customerRemark: customerRemark,
      merchantRemark: merchantRemark ?? this.merchantRemark,
      productId: productId,
      contactName: contactName,
      contactPhone: contactPhone,
      sourceType: sourceType,
      quantity: quantity,
      remark: remark,
      actualAmount: actualAmount,
      createdAt: createdAt,
      updatedAt: updatedAt,
      shopId: shopId,
      userId: userId,
    );
  }
}

// Wrapper for the paginated response
class OrderListData {
  final List<MerchantOrder> list;
  final int total;
  final int page;
  final int pageSize;

  OrderListData({
    required this.list,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  factory OrderListData.fromJson(Map<String, dynamic> json) {
    var rawList = (json['orders'] ?? json['list']) as List? ?? [];
    return OrderListData(
      list: rawList.map((e) => MerchantOrder.fromJson(e)).toList(),
      total: json['total'] ?? json['business_total'] ?? 0,
      page: json['page'] ?? 1,
      pageSize: json['page_size'] ?? 20,
    );
  }
}
