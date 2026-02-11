import 'package:dio/dio.dart';
import 'package:petmerchant/apis/services/api_service.dart';
import 'package:petmerchant/apis/services/secureStorageServices.dart';
import 'package:petmerchant/constants/constants.dart';
import 'package:petmerchant/models/authModels/merchant_auth_models.dart';
import 'package:petmerchant/models/financialStatementModels/merchant_financial_statement_models.dart';

class MerchantFinanceRepository {
  final ApiService _apiService;
  final StorageService _storageService;

  MerchantFinanceRepository(this._apiService, this._storageService);

  Future<Options> _getAuthOptions() async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception("Please login first.");
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  // --- STATEMENTS ---

  // 13.1 Create Statement
  Future<ApiResponse<void>> createStatement({
    required String periodType,
    required String startDate,
    required String endDate,
  }) async {
    try {
      final response = await _apiService.client.post(
        Constants.statementsEndpoint,
        data: {
          'period_type': periodType,
          'start_date': startDate,
          'end_date': endDate,
        },
        options: await _getAuthOptions(),
      );
      return ApiResponse(
        success: response.data['success'] ?? false,
        message: response.data['message'] ?? '',
        code: response.data['code'] ?? 0,
        data: null,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 13.2 Get Statement List
  Future<ApiResponse<FinanceListData<FinancialStatement>>> getStatements({
    int page = 1,
    int pageSize = 20,
    String? periodType,
    int? status,
  }) async {
    try {
      final response = await _apiService.client.get(
        Constants.statementsEndpoint,
        queryParameters: {
          'page': page,
          'page_size': pageSize,
          if (periodType != null) 'period_type': periodType,
          if (status != null) 'status': status,
        },
        options: await _getAuthOptions(),
      );
      return ApiResponse.fromJson(
        response.data,
        (data) => FinanceListData.fromJson(
          data,
          (i) => FinancialStatement.fromJson(i),
        ),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 13.3 Get Statement Details
  Future<ApiResponse<FinancialStatement>> getStatementDetail(int id) async {
    try {
      final response = await _apiService.client.get(
        "${Constants.statementsEndpoint}/$id",
        options: await _getAuthOptions(),
      );
      return ApiResponse.fromJson(
        response.data,
        (data) => FinancialStatement.fromJson(data),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 13.4 Confirm Statement
  Future<ApiResponse<void>> confirmStatement(int id) async {
    try {
      final response = await _apiService.client.put(
        "${Constants.statementsEndpoint}/$id/confirm",
        options: await _getAuthOptions(),
      );
      return ApiResponse(
        success: response.data['success'] ?? false,
        message: response.data['message'] ?? '',
        code: response.data['code'] ?? 0,
        data: null,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // --- WITHDRAWALS ---

  // 13.5 Request Withdrawal
  Future<ApiResponse<void>> requestWithdrawal({
    required double amount,
    required String accountType,
    required String accountNumber,
    required String accountName,
  }) async {
    try {
      final response = await _apiService.client.post(
        Constants.withdrawalsEndpoint,
        data: {
          'amount': amount,
          'account_type': accountType,
          'account_number': accountNumber,
          'account_name': accountName,
        },
        options: await _getAuthOptions(),
      );
      return ApiResponse(
        success: response.data['success'] ?? false,
        message: response.data['message'] ?? '',
        code: response.data['code'] ?? 0,
        data: null,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 13.6 Get Withdrawal List
  Future<ApiResponse<FinanceListData<WithdrawalRequest>>> getWithdrawals({
    int page = 1,
    int pageSize = 20,
    int? status,
  }) async {
    try {
      final response = await _apiService.client.get(
        Constants.withdrawalsEndpoint,
        queryParameters: {
          'page': page,
          'page_size': pageSize,
          if (status != null) 'status': status,
        },
        options: await _getAuthOptions(),
      );
      return ApiResponse.fromJson(
        response.data,
        (data) => FinanceListData.fromJson(
          data,
          (i) => WithdrawalRequest.fromJson(i),
        ),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 13.7 Get Withdrawal Detail
  Future<ApiResponse<WithdrawalRequest>> getWithdrawalDetail(int id) async {
    try {
      final response = await _apiService.client.get(
        "${Constants.withdrawalsEndpoint}/$id",
        options: await _getAuthOptions(),
      );
      return ApiResponse.fromJson(
        response.data,
        (data) => WithdrawalRequest.fromJson(data),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // --- ACCOUNT INFO ---

  // 13.8 Get Store Account Info
  Future<ApiResponse<StoreAccountInfo>> getAccountInfo() async {
    try {
      final response = await _apiService.client.get(
        Constants.financeAccountEndpoint,
        options: await _getAuthOptions(),
      );
      return ApiResponse.fromJson(
        response.data,
        (data) => StoreAccountInfo.fromJson(data),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // --- REFUNDS ---

  // 13.9 Create Refund Record
  Future<ApiResponse<void>> createRefund({
    required int orderId,
    required String orderNo,
    required double amount,
    required String reason,
    required String channel,
  }) async {
    try {
      final response = await _apiService.client.post(
        Constants.refundRecordsEndpoint,
        data: {
          'order_id': orderId,
          'order_no': orderNo,
          'refund_amount': amount,
          'refund_reason': reason,
          'refund_channel': channel,
        },
        options: await _getAuthOptions(),
      );
      return ApiResponse(
        success: response.data['success'] ?? false,
        message: response.data['message'] ?? '',
        code: response.data['code'] ?? 0,
        data: null,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 13.10 Get Refund List
  Future<ApiResponse<FinanceListData<RefundRecord>>> getRefunds({
    int page = 1,
    int pageSize = 20,
    int? status,
  }) async {
    try {
      final response = await _apiService.client.get(
        Constants.refundRecordsEndpoint,
        queryParameters: {
          'page': page,
          'page_size': pageSize,
          if (status != null) 'status': status,
        },
        options: await _getAuthOptions(),
      );
      return ApiResponse.fromJson(
        response.data,
        (data) =>
            FinanceListData.fromJson(data, (i) => RefundRecord.fromJson(i)),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 13.11 Process Refund
  Future<ApiResponse<void>> processRefund({
    required int id,
    required int status,
    required String processedBy,
    required String remark,
  }) async {
    try {
      final response = await _apiService.client.put(
        "${Constants.refundRecordsEndpoint}/$id",
        data: {'status': status, 'processed_by': processedBy, 'remark': remark},
        options: await _getAuthOptions(),
      );
      return ApiResponse(
        success: response.data['success'] ?? false,
        message: response.data['message'] ?? '',
        code: response.data['code'] ?? 0,
        data: null,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Exception _handleError(DioException e) {
    String msg = "Network Error";
    if (e.response != null && e.response?.data is Map) {
      msg = e.response?.data['message'] ?? e.message;
    }
    return Exception(msg);
  }
}
