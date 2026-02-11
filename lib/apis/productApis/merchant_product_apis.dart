import 'package:dio/dio.dart';
import 'package:petmerchant/apis/services/api_service.dart';
import 'package:petmerchant/apis/services/secureStorageServices.dart';
import 'package:petmerchant/constants/constants.dart';
import 'package:petmerchant/models/authModels/merchant_auth_models.dart';
import 'package:petmerchant/models/productModels/merchant_product_models.dart';

class MerchantProductRepository {
  final ApiService _apiService;
  final StorageService _storageService;

  MerchantProductRepository(this._apiService, this._storageService);

  Future<Options> _getAuthOptions() async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception("Please login first.");
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  // 8.1 Obtain the Product List
  Future<ApiResponse<List<MerchantProduct>>> getProducts() async {
    try {
      final response = await _apiService.client.get(
        Constants.productListEndpoint,
        options: await _getAuthOptions(),
      );

      // Handle raw list response
      final rawList = response.data is List
          ? response.data
          : (response.data['data'] as List? ?? []);
      final list = (rawList as List)
          .map((e) => MerchantProduct.fromJson(e))
          .toList();

      // Return unified structure
      return ApiResponse<List<MerchantProduct>>(
        success: true, // Assuming success if no exception
        message: "Success",
        code: 200,
        data: list,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 8.2 Obtain Product Details
  Future<ApiResponse<MerchantProduct>> getProductDetail(int id) async {
    try {
      final url = "${Constants.productBaseEndpoint}/$id";
      final response = await _apiService.client.get(
        url,
        options: await _getAuthOptions(),
      );

      return ApiResponse.fromJson(
        response.data,
        (data) => MerchantProduct.fromJson(data),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 8.3 Creating a Product
  Future<ApiResponse<void>> createProduct(MerchantProduct product) async {
    try {
      final response = await _apiService.client.post(
        Constants.createProductEndpoint,
        data: product.toJson(),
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

  // 8.4 Product Update
  Future<ApiResponse<void>> updateProduct(
    int id,
    Map<String, dynamic> updates,
  ) async {
    try {
      final url = "${Constants.productBaseEndpoint}/$id";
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

  // 8.5 Deleting Products
  Future<ApiResponse<void>> deleteProduct(int id) async {
    try {
      final url = "${Constants.productBaseEndpoint}/$id";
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

  // 8.6 Update Product Status
  Future<ApiResponse<void>> updateProductStatus(int id, int status) async {
    try {
      final url = "${Constants.productBaseEndpoint}/$id/status";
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
