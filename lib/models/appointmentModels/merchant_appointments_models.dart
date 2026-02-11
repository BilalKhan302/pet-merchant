class MerchantAppointment {
  final int id;
  final int customerId;
  final int serviceId;
  final int staffId;
  final String appointmentDate;
  final String appointmentTime;
  final int status;
  final String remark;
  final String petInfo; // Kept as string (JSON), parse further if needed
  final String contactName;
  final String contactPhone;

  MerchantAppointment({
    required this.id,
    required this.customerId,
    required this.serviceId,
    required this.staffId,
    required this.appointmentDate,
    required this.appointmentTime,
    required this.status,
    required this.remark,
    required this.petInfo,
    required this.contactName,
    required this.contactPhone,
  });

  factory MerchantAppointment.fromJson(Map<String, dynamic> json) {
    return MerchantAppointment(
      id: json['id'] ?? 0,
      customerId: json['customer_id'] ?? 0,
      serviceId: json['service_id'] ?? 0,
      staffId: json['staff_id'] ?? 0,
      appointmentDate: json['appointment_date'] ?? '',
      appointmentTime: json['appointment_time'] ?? '',
      status: json['status'] ?? 0,
      remark: json['remark'] ?? '',
      // pet_info comes as a JSON string or object; converting to string for safety
      petInfo: json['pet_info'] is Map
          ? json['pet_info'].toString()
          : (json['pet_info'] ?? ''),
      contactName: json['contact_name'] ?? '',
      contactPhone: json['contact_phone'] ?? '',
    );
  }

  // Helper for optimistic updates
  MerchantAppointment copyWith({int? status, String? remark, int? staffId}) {
    return MerchantAppointment(
      id: id,
      customerId: customerId,
      serviceId: serviceId,
      staffId: staffId ?? this.staffId,
      appointmentDate: appointmentDate,
      appointmentTime: appointmentTime,
      status: status ?? this.status,
      remark: remark ?? this.remark,
      petInfo: petInfo,
      contactName: contactName,
      contactPhone: contactPhone,
    );
  }
}

// Wrapper for the paginated response
class AppointmentListData {
  final List<MerchantAppointment> list;
  final int total;
  final int page;
  final int pageSize;

  AppointmentListData({
    required this.list,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  factory AppointmentListData.fromJson(Map<String, dynamic> json) {
    var rawList = json['list'] as List? ?? [];
    return AppointmentListData(
      list: rawList.map((e) => MerchantAppointment.fromJson(e)).toList(),
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      pageSize: json['page_size'] ?? 20,
    );
  }
}
