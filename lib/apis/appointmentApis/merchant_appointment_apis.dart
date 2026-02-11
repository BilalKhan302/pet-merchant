import 'package:dio/dio.dart';
import 'package:petmerchant/apis/services/api_service.dart';
import 'package:petmerchant/apis/services/secureStorageServices.dart';
import 'package:petmerchant/constants/constants.dart';
import 'package:petmerchant/models/appointmentModels/merchant_appointments_models.dart';
import 'package:petmerchant/models/authModels/merchant_auth_models.dart';

class MerchantAppointmentRepository {
  final ApiService _apiService;
  final StorageService _storageService;

  MerchantAppointmentRepository(this._apiService, this._storageService);

  Future<Options> _getAuthOptions() async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception("Please login first.");
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  // 8.1 Get Appointment List
  Future<ApiResponse<AppointmentListData>> getAppointments({
    int? status,
    String? dateRange,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await _apiService.client.get(
        Constants.appointmentListEndpoint,
        queryParameters: {
          if (status != null) 'status': status,
          if (dateRange != null) 'date_range': dateRange,
          'page': page,
          'page_size': pageSize,
        },
        options: await _getAuthOptions(),
      );

      return ApiResponse.fromJson(
        response.data,
        (data) => AppointmentListData.fromJson(data),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 8.2 Get Appointment Details
  Future<ApiResponse<MerchantAppointment>> getAppointmentDetail(int id) async {
    try {
      final url = "${Constants.appointmentBaseEndpoint}/$id";
      final response = await _apiService.client.get(
        url,
        options: await _getAuthOptions(),
      );

      return ApiResponse.fromJson(
        response.data,
        (data) => MerchantAppointment.fromJson(data),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 8.3 Update Appointment Status
  Future<ApiResponse<void>> updateStatus(
    int id,
    int status,
    String remark,
  ) async {
    try {
      final url = "${Constants.appointmentBaseEndpoint}/$id/status";
      final response = await _apiService.client.put(
        url,
        data: {'status': status, 'remark': remark},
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

  // 8.4 Confirm Appointment
  Future<ApiResponse<void>> confirmAppointment(
    int id,
    int staffId,
    String remark,
  ) async {
    try {
      final url = "${Constants.appointmentBaseEndpoint}/$id/confirm";
      final response = await _apiService.client.post(
        url,
        data: {'staff_id': staffId, 'remark': remark},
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
