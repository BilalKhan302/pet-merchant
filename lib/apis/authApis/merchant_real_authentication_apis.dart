import 'package:dio/dio.dart';
import 'package:petmerchant/apis/services/api_service.dart';
import 'package:petmerchant/apis/services/secureStorageServices.dart';
import 'package:petmerchant/constants/constants.dart';
import 'package:petmerchant/models/authModels/merchant_auth_models.dart';
import 'package:petmerchant/models/authModels/merchant_real_authentication_models.dart';

class MerchantVerificationRepository {
  final ApiService _apiService;
  final StorageService _storageService;

  MerchantVerificationRepository(this._apiService, this._storageService);

  Future<Options> _getAuthOptions() async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception("Please login first.");
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  // 5.1 Get Authentication Status
  Future<ApiResponse<VerificationStatus>> getVerificationStatus() async {
    try {
      final response = await _apiService.client.get(
        Constants.verificationStatusEndpoint,
        options: await _getAuthOptions(),
      );
      return ApiResponse.fromJson(
        response.data,
        (data) => VerificationStatus.fromJson(data),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 5.2 Submit Authentication Information
  Future<ApiResponse<void>> submitVerification(VerificationInfo info) async {
    try {
      final response = await _apiService.client.post(
        Constants.submitVerificationEndpoint,
        data: info.toJson(),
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

  // 5.3 Get Authentication Information
  Future<ApiResponse<VerificationInfo>> getVerificationInfo() async {
    try {
      final response = await _apiService.client.get(
        Constants.verificationInfoEndpoint,
        options: await _getAuthOptions(),
      );
      return ApiResponse.fromJson(
        response.data,
        (data) => VerificationInfo.fromJson(data),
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
