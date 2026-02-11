import 'package:dio/dio.dart';
import 'package:petmerchant/apis/services/api_service.dart';
import 'package:petmerchant/apis/services/secureStorageServices.dart';
import 'package:petmerchant/constants/constants.dart';
import 'package:petmerchant/models/authModels/merchant_auth_models.dart';
import 'package:petmerchant/models/shopModels/merchant_shop_models.dart';

class MerchantShopRepository {
  final ApiService _apiService;
  final StorageService _storageService;

  MerchantShopRepository(this._apiService, this._storageService);

  // Helper for Headers
  Future<Options> _getAuthOptions() async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception("Please login first.");
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  // 4.1 Get Store Information
  Future<ApiResponse<ShopInfo>> getShopInfo() async {
    try {
      final response = await _apiService.client.get(
        Constants.shopInfoEndpoint,
        options: await _getAuthOptions(),
      );
      return ApiResponse.fromJson(
        response.data,
        (data) => ShopInfo.fromJson(data),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 4.1 Create Store Information
  Future<ApiResponse<ShopInfo>> createShopInfo({
    required String name,
    required String phone,
    required String address,
    required String latitude,
    required String longitude,
    required String businessHours,
    required String description,
    required String serviceTypes,
    String? avatar,
  }) async {
    try {
      final response = await _apiService.client.post(
        Constants.shopCreateEndpoint,
        data: {
          'name': name,
          'phone': phone,
          'address': address,
          'latitude': latitude,
          'longitude': longitude,
          'business_hours': businessHours,
          'description': description,
          'service_types': serviceTypes,
          if (avatar != null) 'avatar': avatar,
        },
        options: await _getAuthOptions(),
      );
      return ApiResponse.fromJson(
        response.data,
        (data) => ShopInfo.fromJson(data),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 4.2 Update Store Information
  Future<ApiResponse<void>> updateShopInfo({
    String? name,
    String? phone,
    String? address,
    String? latitude,
    String? longitude,
    String? businessHours,
    String? description,
    String? serviceTypes,
    String? avatar,
  }) async {
    try {
      final response = await _apiService.client.put(
        Constants.shopInfoEndpoint,
        data: {
          if (name != null) 'name': name,
          if (phone != null) 'phone': phone,
          if (address != null) 'address': address,
          if (latitude != null) 'latitude': latitude,
          if (longitude != null) 'longitude': longitude,
          if (businessHours != null) 'business_hours': businessHours,
          if (description != null) 'description': description,
          if (serviceTypes != null) 'service_types': serviceTypes,
          if (avatar != null) 'avatar': avatar,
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

  // 4.3 Update Business Status
  Future<ApiResponse<void>> updateShopStatus({
    required int status,
    String? resumeTime,
  }) async {
    try {
      final response = await _apiService.client.put(
        Constants.shopStatusEndpoint,
        data: {
          'status': status,
          if (resumeTime != null) 'resume_time': resumeTime,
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

  // 4.4 Get Store Photo Album
  Future<ApiResponse<List<ShopPhoto>>> getShopPhotos() async {
    try {
      final response = await _apiService.client.get(
        Constants.shopPhotosEndpoint,
        options: await _getAuthOptions(),
      );

      // Special handling since the "data" field is a List, not a Map
      final rawList = response.data['data'] as List? ?? [];
      final photos = rawList.map((e) => ShopPhoto.fromJson(e)).toList();

      return ApiResponse<List<ShopPhoto>>(
        success: response.data['success'] ?? false,
        message: response.data['message'] ?? '',
        code: response.data['code'] ?? 0,
        data: photos,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 4.5 Add Store Photos
  Future<ApiResponse<void>> addShopPhoto({
    required String imageUrl,
    required String imageType,
    int sortOrder = 1,
  }) async {
    try {
      final response = await _apiService.client.post(
        Constants.shopPhotosEndpoint,
        data: {
          'image_url': imageUrl,
          'image_type': imageType,
          'sort_order': sortOrder,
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

  // 4.6 Delete Store Photos
  Future<ApiResponse<void>> deleteShopPhoto(int id) async {
    try {
      final response = await _apiService.client.delete(
        "${Constants.shopPhotosEndpoint}/$id", // Manually append ID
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
