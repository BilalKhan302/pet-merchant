import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petmerchant/apis/financialStatementApis/merchant_financial_statement_apis.dart';
import 'package:petmerchant/apis/services/getIt_locator.dart';
import 'package:petmerchant/models/financialStatementModels/merchant_financial_statement_models.dart';

// 1. State Class
class MerchantFinanceState {
  final bool isLoading;

  // Lists
  final List<FinancialStatement> statements;
  final List<WithdrawalRequest> withdrawals;
  final List<RefundRecord> refunds;

  // Details
  final FinancialStatement? selectedStatement;
  final WithdrawalRequest? selectedWithdrawal;
  final StoreAccountInfo? accountInfo;

  // Pagination Info (Generic or specific based on current view)
  final int total;
  final int currentPage;

  final String? error;
  final String? successMsg;

  MerchantFinanceState({
    this.isLoading = false,
    this.statements = const [],
    this.withdrawals = const [],
    this.refunds = const [],
    this.selectedStatement,
    this.selectedWithdrawal,
    this.accountInfo,
    this.total = 0,
    this.currentPage = 1,
    this.error,
    this.successMsg,
  });

  MerchantFinanceState copyWith({
    bool? isLoading,
    List<FinancialStatement>? statements,
    List<WithdrawalRequest>? withdrawals,
    List<RefundRecord>? refunds,
    FinancialStatement? selectedStatement,
    WithdrawalRequest? selectedWithdrawal,
    StoreAccountInfo? accountInfo,
    int? total,
    int? currentPage,
    String? error,
    String? successMsg,
  }) {
    return MerchantFinanceState(
      isLoading: isLoading ?? this.isLoading,
      statements: statements ?? this.statements,
      withdrawals: withdrawals ?? this.withdrawals,
      refunds: refunds ?? this.refunds,
      selectedStatement: selectedStatement ?? this.selectedStatement,
      selectedWithdrawal: selectedWithdrawal ?? this.selectedWithdrawal,
      accountInfo: accountInfo ?? this.accountInfo,
      total: total ?? this.total,
      currentPage: currentPage ?? this.currentPage,
      error: error,
      successMsg: successMsg,
    );
  }
}

// 2. Notifier
class MerchantFinanceNotifier extends Notifier<MerchantFinanceState> {
  late final MerchantFinanceRepository _repository;

  @override
  MerchantFinanceState build() {
    _repository = getIt<MerchantFinanceRepository>();
    return MerchantFinanceState();
  }

  // --- 13.1 & 13.2 Statements ---
  Future<void> fetchStatements({
    String? periodType,
    int? status,
    int page = 1,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.getStatements(
        periodType: periodType,
        status: status,
        page: page,
      );
      if ((response.success || response.code == 200) && response.data != null) {
        state = state.copyWith(
          isLoading: false,
          statements: response.data!.list,
          total: response.data!.total,
          currentPage: response.data!.page,
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> createStatement({
    required String type,
    required String start,
    required String end,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.createStatement(
        periodType: type,
        startDate: start,
        endDate: end,
      );
      if (response.success || response.code == 200) {
        state = state.copyWith(successMsg: "Statement Created");
        await fetchStatements(); // Refresh list
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 13.3 & 13.4 Statement Details & Confirm ---
  Future<void> getStatementDetail(int id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.getStatementDetail(id);
      if ((response.success || response.code == 200) && response.data != null) {
        state = state.copyWith(
          isLoading: false,
          selectedStatement: response.data,
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> confirmStatement(int id) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.confirmStatement(id);
      if (response.success || response.code == 200) {
        state = state.copyWith(successMsg: "Statement Confirmed");
        // Optimistic update
        if (state.selectedStatement?.id == id) {
          // Assuming 1 = Confirmed
          // Note: Creating a new object manually since copyWith is limited on nested models in this example
          // In a real app, use deep copy or re-fetch
          await getStatementDetail(id);
        }
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 13.5 & 13.6 Withdrawals ---
  Future<void> fetchWithdrawals({int? status, int page = 1}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.getWithdrawals(
        status: status,
        page: page,
      );
      if ((response.success || response.code == 200) && response.data != null) {
        state = state.copyWith(
          isLoading: false,
          withdrawals: response.data!.list,
          total: response.data!.total,
          currentPage: response.data!.page,
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> requestWithdrawal({
    required double amount,
    required String type,
    required String number,
    required String name,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.requestWithdrawal(
        amount: amount,
        accountType: type,
        accountNumber: number,
        accountName: name,
      );
      if (response.success || response.code == 200) {
        state = state.copyWith(successMsg: "Withdrawal Requested");
        await fetchWithdrawals(); // Refresh list
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 13.8 Account Info ---
  Future<void> fetchAccountInfo() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.getAccountInfo();
      if ((response.success || response.code == 200) && response.data != null) {
        state = state.copyWith(isLoading: false, accountInfo: response.data);
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 13.9, 13.10, 13.11 Refunds ---
  Future<void> fetchRefunds({int? status, int page = 1}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.getRefunds(status: status, page: page);
      if ((response.success || response.code == 200) && response.data != null) {
        state = state.copyWith(
          isLoading: false,
          refunds: response.data!.list,
          total: response.data!.total,
          currentPage: response.data!.page,
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> createRefund({
    required int orderId,
    required String orderNo,
    required double amount,
    required String reason,
    required String channel,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.createRefund(
        orderId: orderId,
        orderNo: orderNo,
        amount: amount,
        reason: reason,
        channel: channel,
      );
      if (response.success || response.code == 200) {
        state = state.copyWith(successMsg: "Refund Record Created");
        await fetchRefunds(); // Refresh list
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> processRefund({
    required int id,
    required int status,
    required String processedBy,
    required String remark,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.processRefund(
        id: id,
        status: status,
        processedBy: processedBy,
        remark: remark,
      );
      if (response.success || response.code == 200) {
        state = state.copyWith(successMsg: "Refund Processed");
        await fetchRefunds(); // Refresh list
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void clearMessages() {
    state = state.copyWith(error: null, successMsg: null);
  }
}

// 3. Provider Definition
final merchantFinanceProvider =
    NotifierProvider<MerchantFinanceNotifier, MerchantFinanceState>(() {
      return MerchantFinanceNotifier();
    });
