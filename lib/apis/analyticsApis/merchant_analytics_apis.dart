import 'package:dio/dio.dart';
import 'package:petmerchant/apis/services/api_service.dart';
import 'package:petmerchant/apis/services/secureStorageServices.dart';
import 'package:petmerchant/constants/constants.dart';
import 'package:petmerchant/models/analyticsModels/merchant_analytics_models.dart';
import 'package:petmerchant/models/authModels/merchant_auth_models.dart';

class MerchantAnalyticsRepository {
  final ApiService _apiService;
  final StorageService _storageService;

  MerchantAnalyticsRepository(this._apiService, this._storageService);

  Future<Options> _getAuthOptions() async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception("Please login first.");
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  // 12.1 Dashboard Overview
  Future<ApiResponse<AnalyticsDashboard>> getDashboard({String? date}) async {
    try {
      final response = await _apiService.client.get(
        Constants.analyticsDashboard, // Add this to constants
        queryParameters: date != null ? {'date': date} : null,
        options: await _getAuthOptions(),
      );
      return ApiResponse.fromJson(
        response.data,
        (data) => AnalyticsDashboard.fromJson(data),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 12.2 Service Distribution
  Future<ApiResponse<List<ServiceDistribution>>> getServiceDistribution({
    required String startDate,
    required String endDate,
  }) async {
    try {
      final response = await _apiService.client.get(
        Constants.analyticsServiceDist, // Add this to constants
        queryParameters: {'start_date': startDate, 'end_date': endDate},
        options: await _getAuthOptions(),
      );

      // Handle list response
      final rawList = response.data['data'] as List? ?? [];
      final list = rawList.map((e) => ServiceDistribution.fromJson(e)).toList();

      return ApiResponse<List<ServiceDistribution>>(
        success: response.data['success'] ?? false,
        message: response.data['message'] ?? '',
        code: response.data['code'] ?? 0,
        data: list,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 12.3 Order Reports
  Future<ApiResponse<OrderReportData>> getOrderReports({
    required String startDate,
    required String endDate,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await _apiService.client.get(
        Constants.analyticsOrderReport, // Add this to constants
        queryParameters: {
          'start_date': startDate,
          'end_date': endDate,
          'page': page,
          'page_size': pageSize,
        },
        options: await _getAuthOptions(),
      );
      return ApiResponse.fromJson(
        response.data,
        (data) => OrderReportData.fromJson(data),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 12.4 Staff Performance
  Future<ApiResponse<List<StaffPerformance>>> getStaffPerformance({
    required String startDate,
    required String endDate,
  }) async {
    try {
      final response = await _apiService.client.get(
        Constants.analyticsStaffPerf, // Add this to constants
        queryParameters: {'start_date': startDate, 'end_date': endDate},
        options: await _getAuthOptions(),
      );

      final rawList = response.data['data'] as List? ?? [];
      final list = rawList.map((e) => StaffPerformance.fromJson(e)).toList();

      return ApiResponse(
        success: response.data['success'] ?? false,
        message: response.data['message'] ?? '',
        code: response.data['code'] ?? 0,
        data: list,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 12.5 Sales Ranking (Top Services)
  Future<ApiResponse<List<TopService>>> getTopServices({
    required String startDate,
    required String endDate,
    int limit = 10,
  }) async {
    try {
      final response = await _apiService.client.get(
        Constants.analyticsTopServices, // Add this to constants
        queryParameters: {
          'start_date': startDate,
          'end_date': endDate,
          'limit': limit,
        },
        options: await _getAuthOptions(),
      );

      final rawList = response.data['data'] as List? ?? [];
      final list = rawList.map((e) => TopService.fromJson(e)).toList();

      return ApiResponse(
        success: response.data['success'] ?? false,
        message: response.data['message'] ?? '',
        code: response.data['code'] ?? 0,
        data: list,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 12.6 Trend Analysis
  Future<ApiResponse<List<TrendData>>> getTrendAnalysis({
    required String startDate,
    required String endDate,
    String periodType = 'daily',
  }) async {
    try {
      final response = await _apiService.client.get(
        Constants.analyticsTrend, // Add this to constants
        queryParameters: {
          'start_date': startDate,
          'end_date': endDate,
          'period_type': periodType,
        },
        options: await _getAuthOptions(),
      );

      final rawList = response.data['data'] as List? ?? [];
      final list = rawList.map((e) => TrendData.fromJson(e)).toList();

      return ApiResponse(
        success: response.data['success'] ?? false,
        message: response.data['message'] ?? '',
        code: response.data['code'] ?? 0,
        data: list,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 12.7 Refund Statistics
  Future<ApiResponse<RefundStats>> getRefundStats({
    required String startDate,
    required String endDate,
  }) async {
    try {
      final response = await _apiService.client.get(
        Constants.analyticsRefundStats, // Add this to constants
        queryParameters: {'start_date': startDate, 'end_date': endDate},
        options: await _getAuthOptions(),
      );
      return ApiResponse.fromJson(
        response.data,
        (data) => RefundStats.fromJson(data),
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
