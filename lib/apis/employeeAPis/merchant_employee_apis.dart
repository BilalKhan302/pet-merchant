import 'package:dio/dio.dart';
import 'package:petmerchant/apis/services/api_service.dart';
import 'package:petmerchant/apis/services/secureStorageServices.dart';
import 'package:petmerchant/constants/constants.dart';
import 'package:petmerchant/models/authModels/merchant_auth_models.dart';
import 'package:petmerchant/models/employeeModels/merchant_employee_models.dart';

class MerchantStaffRepository {
  final ApiService _apiService;
  final StorageService _storageService;

  MerchantStaffRepository(this._apiService, this._storageService);

  Future<Options> _getAuthOptions() async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception("Please login first.");
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  // 7.1 Get Employee List
  Future<ApiResponse<List<MerchantStaffMember>>> getStaffList({
    String? category,
  }) async {
    try {
      final response = await _apiService.client.get(
        Constants.staffListEndpoint,
        queryParameters: category != null ? {'category': category} : null,
        options: await _getAuthOptions(),
      );

      // Handle raw list response: [ {...}, {...} ]
      // Or wrapped response: { code: 200, data: [...] }

      List<MerchantStaffMember> list = [];
      if (response.data is List) {
        list = (response.data as List)
            .map((e) => MerchantStaffMember.fromJson(e))
            .toList();
        return ApiResponse(
          success: true,
          code: 200,
          message: "Success",
          data: list,
        );
      } else {
        // Assume wrapped structure
        final rawList = response.data['data'] as List? ?? [];
        list = rawList.map((e) => MerchantStaffMember.fromJson(e)).toList();

        return ApiResponse(
          success: response.data['success'] ?? false,
          message: response.data['message'] ?? '',
          code: response.data['code'] ?? 0,
          data: list,
        );
      }
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 7.2 Create Employee
  Future<ApiResponse<void>> createStaff(MerchantStaffMember staff) async {
    try {
      final response = await _apiService.client.post(
        Constants.createStaffEndpoint,
        data: staff.toJson(),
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

  // 7.3 Update Employee Information
  Future<ApiResponse<void>> updateStaff(
    int id,
    Map<String, dynamic> updates,
  ) async {
    try {
      final url = "${Constants.staffBaseEndpoint}/$id";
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

  // 7.4 Delete Employee
  Future<ApiResponse<void>> deleteStaff(int id) async {
    try {
      final url = "${Constants.staffBaseEndpoint}/$id";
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

  // 7.5 Update Employee Status
  Future<ApiResponse<void>> updateStaffStatus(int id, int status) async {
    try {
      final url = "${Constants.staffBaseEndpoint}/$id/status";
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

  // 7.6 Get Employee Details
  Future<ApiResponse<MerchantStaffMember>> getStaffDetail(int id) async {
    try {
      final url = "${Constants.staffBaseEndpoint}/$id";
      final response = await _apiService.client.get(
        url,
        options: await _getAuthOptions(),
      );

      return ApiResponse.fromJson(
        response.data,
        (data) => MerchantStaffMember.fromJson(data),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // --- 7.7 Staff Type Management (NEW) ---

  // 10.1 Retrieving the List of Employee Types
  Future<ApiResponse<List<MerchantEmployeeType>>> getStaffTypes() async {
    try {
      final response = await _apiService.client.get(
        Constants.staffTypesEndpoint,
        options: await _getAuthOptions(),
      );

      if (response.data is List) {
        final list = (response.data as List)
            .map((e) => MerchantEmployeeType.fromJson(e))
            .toList();
        return ApiResponse(
          success: true,
          code: 200,
          message: "Success",
          data: list,
        );
      } else {
        final rawList = response.data['data'] as List? ?? [];
        final list = rawList
            .map((e) => MerchantEmployeeType.fromJson(e))
            .toList();
        return ApiResponse(
          success: response.data['success'] ?? false,
          message: response.data['message'] ?? '',
          code: response.data['code'] ?? 0,
          data: list,
        );
      }
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 10.2 Creating Employee Types
  Future<ApiResponse<void>> createStaffType(MerchantEmployeeType type) async {
    try {
      final response = await _apiService.client.post(
        Constants.staffTypesEndpoint,
        data: type.toJson(),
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

  // 10.3 Update Employee Types
  Future<ApiResponse<void>> updateStaffType(
    int id,
    Map<String, dynamic> updates,
  ) async {
    try {
      final url = "${Constants.staffTypesBaseEndpoint}/$id";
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

  // 10.4 Delete Employee Types
  Future<ApiResponse<void>> deleteStaffType(int id) async {
    try {
      final url = "${Constants.staffTypesBaseEndpoint}/$id";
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

  Exception _handleError(DioException e) {
    String msg = "Network Error";
    if (e.response != null && e.response?.data is Map) {
      msg = e.response?.data['message'] ?? e.message;
    }
    return Exception(msg);
  }
}
