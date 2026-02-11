// 1. Verification Status Model
class VerificationStatus {
  final int status; // 0: Not Submitted, 1: Pending, 2: Approved, 3: Rejected
  final String reason;

  VerificationStatus({required this.status, required this.reason});

  factory VerificationStatus.fromJson(Map<String, dynamic> json) {
    return VerificationStatus(
      status: json['verification_status'] ?? 0,
      reason: json['verification_reason'] ?? '',
    );
  }
}

// 2. Verification Info Model (Used for both submission and retrieval)
class VerificationInfo {
  final String businessLicense;
  final String idCardFront;
  final String idCardBack;
  final String shopEntrance;
  final String shopInterior;

  VerificationInfo({
    required this.businessLicense,
    required this.idCardFront,
    required this.idCardBack,
    required this.shopEntrance,
    required this.shopInterior,
  });

  factory VerificationInfo.fromJson(Map<String, dynamic> json) {
    return VerificationInfo(
      businessLicense: json['business_license'] ?? '',
      idCardFront: json['id_card_front'] ?? '',
      idCardBack: json['id_card_back'] ?? '',
      shopEntrance: json['shop_entrance'] ?? '',
      shopInterior: json['shop_interior'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'business_license': businessLicense,
      'id_card_front': idCardFront,
      'id_card_back': idCardBack,
      'shop_entrance': shopEntrance,
      'shop_interior': shopInterior,
    };
  }
}
