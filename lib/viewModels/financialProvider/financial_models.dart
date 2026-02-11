class AccountSummary {
  final double withdrawable;
  final double monthlyRevenue;
  final double platformCommission;

  AccountSummary({
    required this.withdrawable,
    required this.monthlyRevenue,
    required this.platformCommission,
  });
}

class BillItem {
  final String id;
  final String titleKey;
  final String timestamp;
  final double amount;
  final bool isRevenue;

  BillItem({
    required this.id,
    required this.titleKey,
    required this.timestamp,
    required this.amount,
    required this.isRevenue,
  });
}

class WithdrawalRecord {
  final String id;
  final double amount;
  final String timestamp;
  final String statusKey;

  WithdrawalRecord({
    required this.id,
    required this.amount,
    required this.timestamp,
    required this.statusKey,
  });
}
