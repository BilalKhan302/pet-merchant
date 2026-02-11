import 'dart:io';
import 'package:dio/dio.dart';
import 'package:petmerchant/apis/services/api_service.dart';
import 'package:petmerchant/apis/services/secureStorageServices.dart';
import 'package:petmerchant/constants/constants.dart';
import 'package:petmerchant/models/authModels/merchant_auth_models.dart';
import 'package:petmerchant/models/mediaModels/oss_upload_models.dart';

class OssRepository {
  final ApiService _apiService;
  final StorageService _storageService;

  OssRepository(this._apiService, this._storageService);

  Future<Options> _getAuthOptions() async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception("Please login first.");
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  // 14.1 Single File Upload
  Future<ApiResponse<OssUploadResponse>> uploadFile(
    File file, {
    String directory = "general",
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          file.path,
          filename: file.path.split('/').last,
        ),
        'directory': directory,
      });

      final response = await _apiService.client.post(
        Constants.ossUploadEndpoint,
        data: formData,
        options: await _getAuthOptions(),
      );

      return ApiResponse<OssUploadResponse>(
        success: response.data['success'] ?? false,
        message: response.data['message'] ?? '',
        code: response.data['code'] ?? 0,
        data: response.data['data'] != null
            ? OssUploadResponse.fromJson(response.data['data'])
            : null,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // 14.2 Multiple File Upload
  Future<ApiResponse<List<OssUploadResponse>>> uploadMultipleFiles(
    List<File> files, {
    String directory = "general",
  }) async {
    try {
      final List<MultipartFile> multipartFiles = [];
      for (var file in files) {
        multipartFiles.add(
          await MultipartFile.fromFile(
            file.path,
            filename: file.path.split('/').last,
          ),
        );
      }

      final formData = FormData.fromMap({
        'files[]': multipartFiles,
        'directory': directory,
      });

      final response = await _apiService.client.post(
        Constants.ossUploadMultipleEndpoint,
        data: formData,
        options: await _getAuthOptions(),
      );

      final rawList = response.data['data'] as List? ?? [];
      final list = rawList.map((e) => OssUploadResponse.fromJson(e)).toList();

      return ApiResponse<List<OssUploadResponse>>(
        success: response.data['success'] ?? false,
        message: response.data['message'] ?? '',
        code: response.data['code'] ?? 0,
        data: list,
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
