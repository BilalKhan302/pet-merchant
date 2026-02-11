// 1. Store Information Model
class ShopInfo {
  final int id;
  final String name;
  final String phone;
  final String address;
  final String latitude;
  final String longitude;
  final String businessHours;
  final String description;
  final String serviceTypes;
  final int status;
  final String avatar;

  ShopInfo({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.businessHours,
    required this.description,
    required this.serviceTypes,
    required this.status,
    required this.avatar,
  });

  factory ShopInfo.fromJson(Map<String, dynamic> json) {
    return ShopInfo(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      latitude: json['latitude'] ?? '',
      longitude: json['longitude'] ?? '',
      businessHours: json['business_hours'] ?? '',
      description: json['description'] ?? '',
      serviceTypes: json['service_types'] ?? '',
      status: json['status'] ?? 0,
      avatar: json['avatar'] ?? '',
    );
  }

  // Helper for optimistic updates
  ShopInfo copyWith({
    String? name,
    String? phone,
    String? address,
    String? latitude,
    String? longitude,
    String? businessHours,
    String? description,
    String? serviceTypes,
    int? status,
    String? avatar,
  }) {
    return ShopInfo(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      businessHours: businessHours ?? this.businessHours,
      description: description ?? this.description,
      serviceTypes: serviceTypes ?? this.serviceTypes,
      status: status ?? this.status,
      avatar: avatar ?? this.avatar,
    );
  }
}

// 2. Store Photo Model
class ShopPhoto {
  final int id;
  final String imageUrl;
  final String imageType;
  final int sortOrder;
  final int status;

  ShopPhoto({
    required this.id,
    required this.imageUrl,
    required this.imageType,
    required this.sortOrder,
    required this.status,
  });

  factory ShopPhoto.fromJson(Map<String, dynamic> json) {
    return ShopPhoto(
      id: json['id'] ?? 0,
      imageUrl: json['image_url'] ?? '',
      imageType: json['image_type'] ?? '',
      sortOrder: json['sort_order'] ?? 0,
      status: json['status'] ?? 0,
    );
  }
}
