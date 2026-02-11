import 'package:dio/dio.dart';
import 'package:petmerchant/apis/services/api_service.dart';
import 'package:petmerchant/apis/services/secureStorageServices.dart';
import 'package:petmerchant/constants/constants.dart';
import 'package:petmerchant/models/authModels/merchant_auth_models.dart';
import 'package:petmerchant/models/authModels/merchant_profile_models.dart';

class MerchantProfileRepository {
  final ApiService _apiService;
  final StorageService _storageService;

  MerchantProfileRepository(this._apiService, this._storageService);

  // Helper to get headers with Token
  Future<Options> _getAuthOptions() async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception("Please login first.");
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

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

  // 3.1 Get Merchant Information
  Future<ApiResponse<MerchantProfile>> getProfile() async {
    try {
      final options = await _getAuthOptions();
      final response = await _apiService.client.get(
        Constants.profileEndpoint,
        options: options,
      );
      return _mapResponse(response, (data) => MerchantProfile.fromJson(data));
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 3.2 Update Merchant Information
  Future<ApiResponse<void>> updateProfile({
    String? nickname,
    String? email,
  }) async {
    try {
      final options = await _getAuthOptions();
      final response = await _apiService.client.put(
        Constants.profileEndpoint,
        data: {
          if (nickname != null) 'nickname': nickname,
          if (email != null) 'email': email,
        },
        options: options,
      );
      return _mapResponse<void>(response);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 3.3 Update Avatar
  Future<ApiResponse<void>> updateAvatar(String avatarUrl) async {
    try {
      final options = await _getAuthOptions();
      final response = await _apiService.client.put(
        Constants.updateAvatarEndpoint,
        data: {'Avatar': avatarUrl},
        options: options,
      );
      return _mapResponse<void>(response);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 3.4 Merchant Logout
  Future<ApiResponse<void>> logout() async {
    try {
      final options = await _getAuthOptions();
      final response = await _apiService.client.post(
        Constants.logoutEndpoint,
        options: options,
      );

      // Clear local token upon successful server logout
      await _storageService.deleteToken();

      return _mapResponse<void>(response);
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
