import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:petmerchant/constants/constants.dart'; // Ensure package name matches your pubspec.yaml

class ApiService {
  final Dio _dio;

  ApiService()
    : _dio = Dio(
        BaseOptions(
          baseUrl: Constants.apiBaseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      ) {
    // 👇 ADD INTERCEPTOR HERE
    _dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestHeader: true,
        requestBody: true,
        responseBody: true,
        error: true,
        logPrint: (object) {
          // If the object is a Map or List, pretty print it to avoid truncation
          // and make it easier to read in the logs.
          if (object is String &&
              (object.startsWith('{') || object.startsWith('['))) {
            try {
              final json = jsonDecode(object);
              const encoder = JsonEncoder.withIndent('  ');
              final prettyString = encoder.convert(json);
              // debugPrint splits long output into multiple lines automatically
              debugPrint(prettyString);
              return;
            } catch (_) {
              // Fallback to normal print if it's not valid JSON
            }
          }
          debugPrint(object.toString());
        },
      ),
    );
  }

  Dio get client => _dio;
}
