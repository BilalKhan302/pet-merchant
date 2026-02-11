import 'package:dio/dio.dart';
import 'package:petmerchant/apis/services/api_service.dart';
import 'package:petmerchant/apis/services/secureStorageServices.dart';
import 'package:petmerchant/constants/constants.dart';
import 'package:petmerchant/models/authModels/merchant_auth_models.dart';
import 'package:petmerchant/models/boardingRecordModels/boarding_record_models.dart';

class MerchantBoardingRepository {
  final ApiService _apiService;
  final StorageService _storageService;

  MerchantBoardingRepository(this._apiService, this._storageService);

  Future<Options> _getAuthOptions() async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception("Please login first.");
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  // 10.1 Pet Check-in Registration
  Future<ApiResponse<void>> checkInPet(
    int orderId,
    BoardingCheckInRequest request,
  ) async {
    try {
      final url = "${Constants.orderBaseEndpoint}/$orderId/check-in";
      final response = await _apiService.client.post(
        url,
        data: request.toJson(),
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

  // 10.2 Pet Check-out Settlement
  Future<ApiResponse<void>> checkOutPet(
    int orderId,
    BoardingCheckOutRequest request,
  ) async {
    try {
      final url = "${Constants.orderBaseEndpoint}/$orderId/check-out";
      final response = await _apiService.client.post(
        url,
        data: request.toJson(),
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

  // 10.3 Add Daily Records
  Future<ApiResponse<void>> addDailyRecord(
    int orderId,
    BoardingDailyRecordRequest request,
  ) async {
    try {
      final url = "${Constants.orderBaseEndpoint}/$orderId/daily-record";
      final response = await _apiService.client.post(
        url,
        data: request.toJson(),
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

  // 10.4 Exception Reporting
  Future<ApiResponse<void>> reportException(
    int orderId,
    BoardingExceptionReportRequest request,
  ) async {
    try {
      final url = "${Constants.orderBaseEndpoint}/$orderId/exception-report";
      final response = await _apiService.client.post(
        url,
        data: request.toJson(),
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
