class MerchantServiceItem {
  final int id;
  final int serviceTypeId;
  final String category;
  final String name;
  final String description;
  final double price;
  final int duration;
  final String petTypes;
  final String tags;
  final int status;
  final String imageUrl;
  final int sortOrder;

  MerchantServiceItem({
    required this.id,
    required this.serviceTypeId,
    required this.category,
    required this.name,
    required this.description,
    required this.price,
    required this.duration,
    required this.petTypes,
    required this.tags,
    required this.status,
    required this.imageUrl,
    required this.sortOrder,
  });

  factory MerchantServiceItem.fromJson(Map<String, dynamic> json) {
    return MerchantServiceItem(
      id: json['id'] ?? 0,
      serviceTypeId: json['service_type_id'] ?? 0,
      category: json['category'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      duration: json['duration'] ?? 0,
      petTypes: json['pet_types'] ?? '',
      tags: json['tags'] ?? '',
      status: json['status'] ?? 0,
      imageUrl: json['image_url'] ?? '',
      sortOrder: json['sort_order'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'service_type_id': serviceTypeId,
      'category': category,
      'name': name,
      'description': description,
      'price': price,
      'duration': duration,
      'pet_types': petTypes,
      'tags': tags,
      'image_url': imageUrl,
      'sort_order': sortOrder,
      'status': status,
    };
  }

  // Helper for optimistic updates
  MerchantServiceItem copyWith({
    String? category,
    String? name,
    String? description,
    double? price,
    int? duration,
    String? petTypes,
    String? tags,
    int? status,
    String? imageUrl,
    int? sortOrder,
  }) {
    return MerchantServiceItem(
      id: id,
      serviceTypeId: serviceTypeId,
      category: category ?? this.category,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      duration: duration ?? this.duration,
      petTypes: petTypes ?? this.petTypes,
      tags: tags ?? this.tags,
      status: status ?? this.status,
      imageUrl: imageUrl ?? this.imageUrl,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}

class PublicServiceCategory {
  final int id;
  final String value;
  final String label;

  PublicServiceCategory({
    required this.id,
    required this.value,
    required this.label,
  });

  factory PublicServiceCategory.fromJson(Map<String, dynamic> json) {
    return PublicServiceCategory(
      id: json['id'] ?? 0,
      value: json['value'] ?? '',
      label: json['label'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'value': value, 'label': label};
  }
}
