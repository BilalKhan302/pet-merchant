import 'package:dio/dio.dart';
import 'package:petmerchant/apis/services/api_service.dart';
import 'package:petmerchant/apis/services/secureStorageServices.dart';
import 'package:petmerchant/constants/constants.dart';
import 'package:petmerchant/models/authModels/merchant_auth_models.dart';
import 'package:petmerchant/models/orderModels/merchant_order_models.dart';

class MerchantOrderRepository {
  final ApiService _apiService;
  final StorageService _storageService;

  MerchantOrderRepository(this._apiService, this._storageService);

  Future<Options> _getAuthOptions() async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception("Please login first.");
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  // 9.1 Get Order List
  Future<ApiResponse<OrderListData>> getOrders({
    int? orderStatus,
    int? paymentStatus,
    int? serviceType,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await _apiService.client.get(
        Constants.orderListEndpoint,
        queryParameters: {
          if (orderStatus != null) 'order_status': orderStatus,
          if (paymentStatus != null) 'payment_status': paymentStatus,
          if (serviceType != null) 'service_type': serviceType,
          'page': page,
          'page_size': pageSize,
        },
        options: await _getAuthOptions(),
      );

      return ApiResponse.fromJson(
        response.data,
        (data) => OrderListData.fromJson(data),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 9.2 Get Order Details
  Future<ApiResponse<MerchantOrder>> getOrderDetail(int id) async {
    try {
      final url = "${Constants.orderBaseEndpoint}/$id";
      final response = await _apiService.client.get(
        url,
        options: await _getAuthOptions(),
      );

      return ApiResponse.fromJson(
        response.data,
        (data) => MerchantOrder.fromJson(data),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 9.3 Update Order Status
  Future<ApiResponse<void>> updateOrderStatus(
    int id,
    int status,
    String remark,
  ) async {
    try {
      final url = "${Constants.orderBaseEndpoint}/$id/status";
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

  // 9.4 Process Refund
  Future<ApiResponse<void>> processRefund(
    int id,
    String action,
    String reason,
    double refundAmount,
  ) async {
    try {
      final url = "${Constants.orderBaseEndpoint}/$id/refund";
      final response = await _apiService.client.post(
        url,
        data: {
          'action': action, // 'approve' or 'reject'
          'reason': reason,
          'refund_amount': refundAmount,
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

  Exception _handleError(DioException e) {
    String msg = "Network Error";
    if (e.response != null && e.response?.data is Map) {
      msg = e.response?.data['message'] ?? e.message;
    }
    return Exception(msg);
  }
}
