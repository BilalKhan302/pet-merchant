import 'package:dio/dio.dart';
import 'package:petmerchant/apis/services/api_service.dart';
import 'package:petmerchant/apis/services/secureStorageServices.dart';
import 'package:petmerchant/constants/constants.dart';
import 'package:petmerchant/models/authModels/merchant_auth_models.dart';

class MerchantAuthRepository {
  final ApiService _apiService;
  final StorageService _storageService;

  MerchantAuthRepository(this._apiService, this._storageService);

  // Helper to map Dio Response to ApiResponse
  ApiResponse<T> _mapResponse<T>(
    Response response, [
    T Function(Map<String, dynamic>)? mapper,
  ]) {
    final data = response.data;
    if (mapper != null) {
      return ApiResponse<T>.fromJson(data, mapper);
    }
    return ApiResponse<T>.fromMap(data);
  }

  // --- Helper to handle Auth Response (Login/VerifyLogin) ---
  Future<ApiResponse<MerchantLoginResponse>> _handleLoginResponse(
    Response response,
  ) async {
    final apiResponse = _mapResponse(
      response,
      (data) => MerchantLoginResponse.fromJson(data),
    );

    // If successful (success == true or code == 200), save token
    if (apiResponse.success || apiResponse.code == 200) {
      if (apiResponse.data != null) {
        await _storageService.saveToken(apiResponse.data!.token);
      }
    }
    return apiResponse;
  }

  // 1.1 Merchant Login
  Future<ApiResponse<MerchantLoginResponse>> login({
    required String phone,
    required String password,
  }) async {
    try {
      final response = await _apiService.client.post(
        Constants.loginEndpoint,
        data: {'phone': phone, 'password': password},
      );
      return _handleLoginResponse(response);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 1.2 Merchant Registration
  Future<ApiResponse<void>> register({
    required String phone,
    required String password,
    required String code,
  }) async {
    try {
      final response = await _apiService.client.post(
        Constants.registerEndpoint,
        data: {'phone': phone, 'password': password, 'code': code},
      );
      return _mapResponse<void>(response);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 1.3 Send Verification Code
  Future<ApiResponse<void>> sendVerificationCode({
    required String phone,
  }) async {
    try {
      final response = await _apiService.client.post(
        Constants.sendCodeEndpoint,
        data: {'phone': phone},
      );
      return _mapResponse<void>(response);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 1.4 Verification Code Login
  Future<ApiResponse<MerchantLoginResponse>> verifyCodeLogin({
    required String phone,
    required String code,
  }) async {
    try {
      final response = await _apiService.client.post(
        Constants.verifyCodeLoginEndpoint,
        data: {'phone': phone, 'code': code},
      );
      return _handleLoginResponse(response);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 1.5 Forgot Password
  Future<ApiResponse<void>> forgotPassword({
    required String phone,
    required String newPassword,
    required String code,
  }) async {
    try {
      final response = await _apiService.client.post(
        Constants.forgotPasswordEndpoint,
        data: {'phone': phone, 'new_password': newPassword, 'code': code},
      );
      return _mapResponse<void>(response);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Helper Error Handler
  Exception _handleError(DioException e) {
    String msg = "Network Error";
    if (e.response != null && e.response?.data is Map) {
      final data = e.response?.data as Map;
      msg = data['message'] ?? data['msg'] ?? e.message;
    } else {
      msg = e.message ?? "Unknown Error";
    }
    return Exception(msg);
  }
}
