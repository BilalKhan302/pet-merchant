class MerchantProfile {
  final int id;
  final String phone;
  final String email;
  final String nickname;
  final String avatar;
  final int status;
  final String createdAt;
  final int verificationStatus;
  final String verificationReason;

  MerchantProfile({
    required this.id,
    required this.phone,
    required this.email,
    required this.nickname,
    required this.avatar,
    required this.status,
    required this.createdAt,
    required this.verificationStatus,
    required this.verificationReason,
  });

  factory MerchantProfile.fromJson(Map<String, dynamic> json) {
    return MerchantProfile(
      id: json['id'] ?? 0,
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      nickname: json['nickname'] ?? '',
      avatar: json['avatar'] ?? '',
      status: json['status'] ?? 0,
      createdAt: json['created_at'] ?? '',
      verificationStatus: json['verification_status'] ?? 0,
      verificationReason: json['verification_reason'] ?? '',
    );
  }

  // Helper for local updates (Optimistic UI)
  MerchantProfile copyWith({String? nickname, String? email, String? avatar}) {
    return MerchantProfile(
      id: id,
      phone: phone,
      email: email ?? this.email,
      nickname: nickname ?? this.nickname,
      avatar: avatar ?? this.avatar,
      status: status,
      createdAt: createdAt,
      verificationStatus: verificationStatus,
      verificationReason: verificationReason,
    );
  }
}
