import 'package:dio/dio.dart';
import 'package:petmerchant/apis/services/api_service.dart';
import 'package:petmerchant/apis/services/secureStorageServices.dart';
import 'package:petmerchant/constants/constants.dart';
import 'package:petmerchant/models/authModels/merchant_auth_models.dart';
import 'package:petmerchant/models/serviceModels/merchant_service_models.dart';

class MerchantServiceRepository {
  final ApiService _apiService;
  final StorageService _storageService;

  MerchantServiceRepository(this._apiService, this._storageService);

  Future<Options> _getAuthOptions() async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception("Please login first.");
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  // 6.0 Get Public Service Categories
  Future<ApiResponse<List<PublicServiceCategory>>>
  getPublicServiceCategories() async {
    try {
      final response = await _apiService.client.get(
        Constants.publicServicesEndpoint,
      );

      final rawList = response.data['data'] as List? ?? [];
      final list = rawList
          .map((e) => PublicServiceCategory.fromJson(e))
          .toList();

      return ApiResponse<List<PublicServiceCategory>>(
        success: response.data['success'] ?? false,
        message: response.data['message'] ?? '',
        code: response.data['code'] ?? 0,
        data: list,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 6.1 Get Service List
  Future<ApiResponse<List<MerchantServiceItem>>> getServices() async {
    try {
      final response = await _apiService.client.get(
        Constants.serviceListEndpoint,
        options: await _getAuthOptions(),
      );

      // Handle List Response
      final rawList = response.data['data'] as List? ?? [];
      final list = rawList.map((e) => MerchantServiceItem.fromJson(e)).toList();

      return ApiResponse<List<MerchantServiceItem>>(
        success: response.data['success'] ?? false,
        message: response.data['message'] ?? '',
        code: response.data['code'] ?? 0,
        data: list,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 6.2 Create Service
  Future<ApiResponse<void>> createService(MerchantServiceItem item) async {
    try {
      final response = await _apiService.client.post(
        Constants.createServiceEndpoint,
        data: item.toJson(),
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

  // 6.3 Update Service
  Future<ApiResponse<void>> updateService(
    int id,
    Map<String, dynamic> updates,
  ) async {
    try {
      // Use dynamic base URL logic: /v1/app/services/{id}
      final url = "${Constants.serviceBaseEndpoint}/$id";

      final response = await _apiService.client.put(
        url,
        data: updates,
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

  // 6.4 Delete Service
  Future<ApiResponse<void>> deleteService(int id) async {
    try {
      final url = "${Constants.serviceBaseEndpoint}/$id";

      final response = await _apiService.client.delete(
        url,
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

  // 6.5 Update Service Status
  Future<ApiResponse<void>> updateServiceStatus(int id, int status) async {
    try {
      final url = "${Constants.serviceBaseEndpoint}/$id/status";

      final response = await _apiService.client.put(
        url,
        data: {'status': status},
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
