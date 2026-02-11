// 1. Merchant User Info
class MerchantUser {
  final int id;
  final String phone;
  final String nickname;
  final String avatar;
  final int status;

  MerchantUser({
    required this.id,
    required this.phone,
    required this.nickname,
    required this.avatar,
    required this.status,
  });

  factory MerchantUser.fromJson(Map<String, dynamic> json) {
    return MerchantUser(
      id: json['id'] ?? 0,
      phone: json['phone'] ?? '',
      nickname: json['nickname'] ?? '',
      avatar: json['avatar'] ?? '',
      status: json['status'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phone': phone,
      'nickname': nickname,
      'avatar': avatar,
      'status': status,
    };
  }
}

// 2. Login Response Wrapper (Token + User + Expiry)
class MerchantLoginResponse {
  final String token;
  final MerchantUser userInfo;
  final int expiresAt;

  MerchantLoginResponse({
    required this.token,
    required this.userInfo,
    required this.expiresAt,
  });

  factory MerchantLoginResponse.fromJson(Map<String, dynamic> json) {
    return MerchantLoginResponse(
      token: json['token'] ?? '',
      userInfo: MerchantUser.fromJson(json['user_info'] ?? {}),
      expiresAt: json['expires_at'] ?? 0,
    );
  }
}

// 3. Generic API Response Wrapper
// Structure: { "success": true, "message": "...", "code": 200, "data": ... }
class ApiResponse<T> {
  final bool success;
  final String message;
  final int code;
  final T? data;

  ApiResponse({
    required this.success,
    required this.message,
    required this.code,
    this.data,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    return ApiResponse<T>(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      code: json['code'] ?? 0,
      data: json['data'] != null ? fromJsonT(json['data']) : null,
    );
  }

  /// Helper factory for simple responses (void or raw data)
  factory ApiResponse.fromMap(Map<String, dynamic> json) {
    return ApiResponse<T>(
      success: json['success'] ?? false,
      message: json['message'] ?? (json['msg'] ?? ''),
      code: json['code'] ?? 0,
      data: json['data'] as T?,
    );
  }
}
