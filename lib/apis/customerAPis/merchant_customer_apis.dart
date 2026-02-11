import 'package:dio/dio.dart';
import 'package:petmerchant/apis/services/api_service.dart';
import 'package:petmerchant/apis/services/secureStorageServices.dart';
import 'package:petmerchant/constants/constants.dart';
import 'package:petmerchant/models/authModels/merchant_auth_models.dart';
import 'package:petmerchant/models/customerModels/merchant_customer_models.dart';

class MerchantCustomerRepository {
  final ApiService _apiService;
  final StorageService _storageService;

  MerchantCustomerRepository(this._apiService, this._storageService);

  Future<Options> _getAuthOptions() async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception("Please login first.");
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  // 11.1 Get Customer List
  Future<ApiResponse<CustomerListData>> getCustomerList({
    String? label,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await _apiService.client.get(
        Constants.customerListEndpoint,
        queryParameters: {
          if (label != null) 'label': label,
          'page': page,
          'page_size': pageSize,
        },
        options: await _getAuthOptions(),
      );

      return ApiResponse.fromJson(
        response.data,
        (data) => CustomerListData.fromJson(data),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 11.2 Get Customer Details
  Future<ApiResponse<CustomerDetailResponse>> getCustomerDetail(int id) async {
    try {
      final url = "${Constants.customerBaseEndpoint}/$id";
      final response = await _apiService.client.get(
        url,
        options: await _getAuthOptions(),
      );

      return ApiResponse.fromJson(
        response.data,
        (data) => CustomerDetailResponse.fromJson(data),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 11.3 Get Pet Details
  Future<ApiResponse<PetDetailResponse>> getPetDetail(int id) async {
    try {
      final url = "${Constants.petDetailBaseEndpoint}/$id";
      final response = await _apiService.client.get(
        url,
        options: await _getAuthOptions(),
      );

      return ApiResponse.fromJson(
        response.data,
        (data) => PetDetailResponse.fromJson(data),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 11.4 Retrieve Consumption Records
  Future<ApiResponse<ConsumptionData>> getConsumptionRecords(
    int customerId,
  ) async {
    try {
      final url = "${Constants.customerBaseEndpoint}/$customerId/consumption";
      final response = await _apiService.client.get(
        url,
        options: await _getAuthOptions(),
      );

      return ApiResponse.fromJson(
        response.data,
        (data) => ConsumptionData.fromJson(data),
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
