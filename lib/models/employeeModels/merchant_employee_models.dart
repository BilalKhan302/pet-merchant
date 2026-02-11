class MerchantStaffMember {
  final int id;
  final String name;
  final String phone;
  final String position;
  final String avatar;
  final String skills;
  final String certificates;
  final String workSchedule; // Kept as JSON string
  final int status;

  MerchantStaffMember({
    required this.id,
    required this.name,
    required this.phone,
    required this.position,
    required this.avatar,
    required this.skills,
    required this.certificates,
    required this.workSchedule,
    required this.status,
  });

  factory MerchantStaffMember.fromJson(Map<String, dynamic> json) {
    return MerchantStaffMember(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      position: json['position'] ?? '',
      avatar: json['avatar'] ?? '',
      skills: json['skills'] ?? '',
      certificates: json['certificates'] ?? '',
      // Ensure work_schedule is treated as a string or handle complex object if needed
      workSchedule: json['work_schedule'] is String
          ? json['work_schedule']
          : json['work_schedule']?.toString() ?? '',
      status: int.tryParse(json['status']?.toString() ?? '') ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': phone,
      'position': position,
      'avatar': avatar,
      'skills': skills,
      'certificates': certificates,
      'work_schedule': workSchedule,
      // 'status': status, // Status often updated separately
    };
  }

  // Helper for optimistic UI updates
  MerchantStaffMember copyWith({
    String? name,
    String? phone,
    String? position,
    String? avatar,
    String? skills,
    String? certificates,
    String? workSchedule,
    int? status,
  }) {
    return MerchantStaffMember(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      position: position ?? this.position,
      avatar: avatar ?? this.avatar,
      skills: skills ?? this.skills,
      certificates: certificates ?? this.certificates,
      workSchedule: workSchedule ?? this.workSchedule,
      status: status ?? this.status,
    );
  }
}

class MerchantEmployeeType {
  final int id;
  final String typeName;
  final String description;
  final int status;

  MerchantEmployeeType({
    required this.id,
    required this.typeName,
    required this.description,
    required this.status,
  });

  factory MerchantEmployeeType.fromJson(Map<String, dynamic> json) {
    return MerchantEmployeeType(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      typeName: json['type_name'] ?? '',
      description: json['description'] ?? '',
      status: int.tryParse(json['status']?.toString() ?? '') ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type_name': typeName,
      'description': description,
      'status': status,
    };
  }

  MerchantEmployeeType copyWith({
    int? id,
    String? typeName,
    String? description,
    int? status,
  }) {
    return MerchantEmployeeType(
      id: id ?? this.id,
      typeName: typeName ?? this.typeName,
      description: description ?? this.description,
      status: status ?? this.status,
    );
  }
}
