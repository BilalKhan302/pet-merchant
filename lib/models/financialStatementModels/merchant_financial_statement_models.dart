// 13.1 & 13.2 Financial Statement Model
class FinancialStatement {
  final int id;
  final String statementNo;
  final String periodType;
  final String startDate;
  final String endDate;
  final double totalIncome;
  final double totalRefund;
  final double netIncome;
  final int status; // 0: Pending, 1: Confirmed
  final String createdAt;

  FinancialStatement({
    required this.id,
    required this.statementNo,
    required this.periodType,
    required this.startDate,
    required this.endDate,
    required this.totalIncome,
    required this.totalRefund,
    required this.netIncome,
    required this.status,
    required this.createdAt,
  });

  factory FinancialStatement.fromJson(Map<String, dynamic> json) {
    return FinancialStatement(
      id: json['id'] ?? 0,
      statementNo: json['statement_no'] ?? '',
      periodType: json['period_type'] ?? '',
      startDate: json['start_date'] ?? '',
      endDate: json['end_date'] ?? '',
      totalIncome: (json['total_income'] as num?)?.toDouble() ?? 0.0,
      totalRefund: (json['total_refund'] as num?)?.toDouble() ?? 0.0,
      netIncome: (json['net_income'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] ?? 0,
      createdAt: json['created_at'] ?? '',
    );
  }
}

// 13.5 & 13.6 Withdrawal Request Model
class WithdrawalRequest {
  final int id;
  final String withdrawalNo;
  final double amount;
  final String accountType;
  final String accountNumber;
  final String accountName;
  final int status; // 0: Pending, 1: Approved, 2: Rejected
  final String requestedAt;
  final String? processedAt;
  final String? remark;

  WithdrawalRequest({
    required this.id,
    required this.withdrawalNo,
    required this.amount,
    required this.accountType,
    required this.accountNumber,
    required this.accountName,
    required this.status,
    required this.requestedAt,
    this.processedAt,
    this.remark,
  });

  factory WithdrawalRequest.fromJson(Map<String, dynamic> json) {
    return WithdrawalRequest(
      id: json['id'] ?? 0,
      withdrawalNo: json['withdrawal_no'] ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      accountType: json['account_type'] ?? '',
      accountNumber: json['account_number'] ?? '',
      accountName: json['account_name'] ?? '',
      status: json['status'] ?? 0,
      requestedAt:
          json['created_at'] ?? '', // Assuming created_at is request time
      processedAt: json['processed_at'],
      remark: json['remark'],
    );
  }
}

// 13.8 Store Account Info
class StoreAccountInfo {
  final double balance;
  final double frozenAmount;
  final double pendingSettlement;
  final String bankAccount;
  final String alipayAccount;

  StoreAccountInfo({
    required this.balance,
    required this.frozenAmount,
    required this.pendingSettlement,
    required this.bankAccount,
    required this.alipayAccount,
  });

  factory StoreAccountInfo.fromJson(Map<String, dynamic> json) {
    return StoreAccountInfo(
      balance: (json['balance'] as num?)?.toDouble() ?? 0.0,
      frozenAmount: (json['frozen_amount'] as num?)?.toDouble() ?? 0.0,
      pendingSettlement:
          (json['pending_settlement'] as num?)?.toDouble() ?? 0.0,
      bankAccount: json['bank_account'] ?? '',
      alipayAccount: json['alipay_account'] ?? '',
    );
  }
}

// 13.9 & 13.10 Refund Record Model
class RefundRecord {
  final int id;
  final int orderId;
  final String orderNo;
  final double refundAmount;
  final String refundReason;
  final String refundChannel;
  final int status; // 0: Pending, 1: Approved, 2: Refunded, 3: Rejected
  final String createdAt;

  RefundRecord({
    required this.id,
    required this.orderId,
    required this.orderNo,
    required this.refundAmount,
    required this.refundReason,
    required this.refundChannel,
    required this.status,
    required this.createdAt,
  });

  factory RefundRecord.fromJson(Map<String, dynamic> json) {
    return RefundRecord(
      id: json['id'] ?? 0,
      orderId: json['order_id'] ?? 0,
      orderNo: json['order_no'] ?? '',
      refundAmount: (json['refund_amount'] as num?)?.toDouble() ?? 0.0,
      refundReason: json['refund_reason'] ?? '',
      refundChannel: json['refund_channel'] ?? '',
      status: json['status'] ?? 0,
      createdAt: json['created_at'] ?? '',
    );
  }
}

// Generic List Data Wrapper (Reused for all lists)
class FinanceListData<T> {
  final List<T> list;
  final int total;
  final int page;
  final int pageSize;

  FinanceListData({
    required this.list,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  factory FinanceListData.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    var rawList = json['list'] as List? ?? [];
    return FinanceListData(
      list: rawList.map((e) => fromJsonT(e)).toList(),
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      pageSize: json['page_size'] ?? 20,
    );
  }
}
