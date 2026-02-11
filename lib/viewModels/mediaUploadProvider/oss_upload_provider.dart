import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petmerchant/apis/mediaUploadApis/oss_upload_apis.dart';
import 'package:petmerchant/apis/services/getIt_locator.dart';
import 'package:petmerchant/constants/constants.dart';
import 'package:petmerchant/models/mediaModels/oss_upload_models.dart';

// 1. State class
class OssUploadState {
  final bool isLoading;
  final String? error;
  final OssUploadResponse? lastUploadedFile;
  final List<OssUploadResponse> lastUploadedFiles;

  OssUploadState({
    this.isLoading = false,
    this.error,
    this.lastUploadedFile,
    this.lastUploadedFiles = const [],
  });

  OssUploadState copyWith({
    bool? isLoading,
    String? error,
    OssUploadResponse? lastUploadedFile,
    List<OssUploadResponse>? lastUploadedFiles,
  }) {
    return OssUploadState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      lastUploadedFile: lastUploadedFile ?? this.lastUploadedFile,
      lastUploadedFiles: lastUploadedFiles ?? this.lastUploadedFiles,
    );
  }
}

// 2. Notifier
class OssUploadNotifier extends Notifier<OssUploadState> {
  late final OssRepository _repository;

  @override
  OssUploadState build() {
    _repository = getIt<OssRepository>();
    return OssUploadState();
  }

  // Helper to ensure absolute URL
  String _getAbsoluteUrl(String url) {
    if (url.startsWith('http')) return url;
    final baseUrl = Constants.apiBaseUrl;
    if (url.startsWith('/')) {
      return '$baseUrl$url';
    }
    return '$baseUrl/$url';
  }

  // Upload single file and return the URL
  Future<String?> uploadFile(File file, {String directory = "general"}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.uploadFile(file, directory: directory);
      if ((response.success || response.code == 200) && response.data != null) {
        final absoluteUrl = _getAbsoluteUrl(response.data!.url);
        final updatedData = response.data!.copyWith(url: absoluteUrl);

        state = state.copyWith(isLoading: false, lastUploadedFile: updatedData);
        return absoluteUrl;
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
        return null;
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return null;
    }
  }

  // Upload multiple files and return the URLs
  Future<List<String>?> uploadMultipleFiles(
    List<File> files, {
    String directory = "general",
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.uploadMultipleFiles(
        files,
        directory: directory,
      );
      if ((response.success || response.code == 200) && response.data != null) {
        final updatedList = response.data!.map((e) {
          return e.copyWith(url: _getAbsoluteUrl(e.url));
        }).toList();

        state = state.copyWith(
          isLoading: false,
          lastUploadedFiles: updatedList,
        );
        return updatedList.map((e) => e.url).toList();
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
        return null;
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return null;
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

// 3. Provider
final ossUploadProvider = NotifierProvider<OssUploadNotifier, OssUploadState>(
  () {
    return OssUploadNotifier();
  },
);
