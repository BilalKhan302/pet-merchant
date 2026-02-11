import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'financial_models.dart';

class FinancialManagementState {
  final AccountSummary summary;
  final List<BillItem> bills;
  final List<WithdrawalRecord> withdrawalRecords;

  FinancialManagementState({
    required this.summary,
    required this.bills,
    required this.withdrawalRecords,
  });

  FinancialManagementState copyWith({
    AccountSummary? summary,
    List<BillItem>? bills,
    List<WithdrawalRecord>? withdrawalRecords,
  }) {
    return FinancialManagementState(
      summary: summary ?? this.summary,
      bills: bills ?? this.bills,
      withdrawalRecords: withdrawalRecords ?? this.withdrawalRecords,
    );
  }
}

class FinancialManagementNotifier extends Notifier<FinancialManagementState> {
  @override
  FinancialManagementState build() {
    return FinancialManagementState(
      summary: AccountSummary(
        withdrawable: 12580.00,
        monthlyRevenue: 38650.00,
        platformCommission: 3865.00,
      ),
      bills: _mockBills,
      withdrawalRecords: _mockWithdrawals,
    );
  }

  static final List<BillItem> _mockBills = [
    BillItem(
      id: '1',
      titleKey: 'fin_type_service',
      timestamp: '2026-01-30 15:20:30',
      amount: 268.00,
      isRevenue: true,
    ),
    BillItem(
      id: '2',
      titleKey: 'fin_type_service',
      timestamp: '2026-01-30 14:15:22',
      amount: 188.00,
      isRevenue: true,
    ),
    BillItem(
      id: '3',
      titleKey: 'fin_type_commission',
      timestamp: '2026-01-30 10:00:00',
      amount: 45.60,
      isRevenue: false,
    ),
    BillItem(
      id: '4',
      titleKey: 'fin_type_service',
      timestamp: '2026-01-29 16:45:18',
      amount: 328.00,
      isRevenue: true,
    ),
    BillItem(
      id: '5',
      titleKey: 'fin_type_service',
      timestamp: '2026-01-29 14:30:45',
      amount: 228.00,
      isRevenue: true,
    ),
  ];

  static final List<WithdrawalRecord> _mockWithdrawals = [
    WithdrawalRecord(
      id: 'w1',
      amount: 5000.00,
      timestamp: '2026-01-20 15:30:00',
      statusKey: 'fin_status_received',
    ),
    WithdrawalRecord(
      id: 'w2',
      amount: 3000.00,
      timestamp: '2026-01-10 10:20:00',
      statusKey: 'fin_status_received',
    ),
    WithdrawalRecord(
      id: 'w3',
      amount: 2000.00,
      timestamp: '2026-01-01 09:15:00',
      statusKey: 'fin_status_received',
    ),
  ];
}

final financialManagementProvider =
    NotifierProvider<FinancialManagementNotifier, FinancialManagementState>(() {
      return FinancialManagementNotifier();
    });
