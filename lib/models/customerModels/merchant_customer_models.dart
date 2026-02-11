// 1. Customer List Item Model
class MerchantCustomer {
  final int id;
  final String nickname;
  final String phone;
  final String avatar;
  final String address;
  final String label;
  final double totalConsumption;
  final String lastServiceAt;
  final int status;

  MerchantCustomer({
    required this.id,
    required this.nickname,
    required this.phone,
    required this.avatar,
    required this.address,
    required this.label,
    required this.totalConsumption,
    required this.lastServiceAt,
    required this.status,
  });

  factory MerchantCustomer.fromJson(Map<String, dynamic> json) {
    return MerchantCustomer(
      id: json['id'] ?? 0,
      nickname: json['nickname'] ?? '',
      phone: json['phone'] ?? '',
      avatar: json['avatar'] ?? '',
      address: json['address'] ?? '',
      label: json['label'] ?? '',
      totalConsumption: (json['total_consumption'] as num?)?.toDouble() ?? 0.0,
      lastServiceAt: json['last_service_at'] ?? '',
      status: json['status'] ?? 0,
    );
  }
}

// 2. Customer Pet Model
class CustomerPet {
  final int id;
  final String name;
  final String type;
  final String breed;
  final String gender;
  final int age;
  final double weight;

  CustomerPet({
    required this.id,
    required this.name,
    required this.type,
    required this.breed,
    required this.gender,
    required this.age,
    required this.weight,
  });

  factory CustomerPet.fromJson(Map<String, dynamic> json) {
    return CustomerPet(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      type: json['type'] ?? '',
      breed: json['breed'] ?? '',
      gender: json['gender'] ?? '',
      age: json['age'] ?? 0,
      weight: (json['weight'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

// 3. Pet Health Record Model
class PetHealthRecord {
  final int id;
  final int petId;
  final String recordDate;
  final double weight;
  final String skinCondition;
  final String generalHealth;

  PetHealthRecord({
    required this.id,
    required this.petId,
    required this.recordDate,
    required this.weight,
    required this.skinCondition,
    required this.generalHealth,
  });

  factory PetHealthRecord.fromJson(Map<String, dynamic> json) {
    return PetHealthRecord(
      id: json['id'] ?? 0,
      petId: json['pet_id'] ?? 0,
      recordDate: json['record_date'] ?? '',
      weight: (json['weight'] as num?)?.toDouble() ?? 0.0,
      skinCondition: json['skin_condition'] ?? '',
      generalHealth: json['general_health'] ?? '',
    );
  }
}

// 4. Wrapper for Customer Detail Response (Customer + Pets)
class CustomerDetailResponse {
  final MerchantCustomer customer;
  final List<CustomerPet> pets;

  CustomerDetailResponse({required this.customer, required this.pets});

  factory CustomerDetailResponse.fromJson(Map<String, dynamic> json) {
    var petsList = json['pets'] as List? ?? [];
    return CustomerDetailResponse(
      customer: MerchantCustomer.fromJson(json['customer'] ?? {}),
      pets: petsList.map((e) => CustomerPet.fromJson(e)).toList(),
    );
  }
}

// 5. Wrapper for Pet Detail Response (Pet + Records)
class PetDetailResponse {
  final CustomerPet pet;
  final List<PetHealthRecord> records;

  PetDetailResponse({required this.pet, required this.records});

  factory PetDetailResponse.fromJson(Map<String, dynamic> json) {
    var recordsList = json['records'] as List? ?? [];
    return PetDetailResponse(
      pet: CustomerPet.fromJson(json['pet'] ?? {}),
      records: recordsList.map((e) => PetHealthRecord.fromJson(e)).toList(),
    );
  }
}

// 6. Consumption Record Model
class ConsumptionData {
  final int customerId;
  final String customerNickname;
  final double totalConsumption;
  final int orderCount;
  final List<dynamic>
  orders; // Dynamic list as specific order structure wasn't fully defined in this snippet

  ConsumptionData({
    required this.customerId,
    required this.customerNickname,
    required this.totalConsumption,
    required this.orderCount,
    required this.orders,
  });

  factory ConsumptionData.fromJson(Map<String, dynamic> json) {
    return ConsumptionData(
      customerId: json['customer_id'] ?? 0,
      customerNickname: json['customer_nickname'] ?? '',
      totalConsumption: (json['total_consumption'] as num?)?.toDouble() ?? 0.0,
      orderCount: json['order_count'] ?? 0,
      orders: json['orders'] as List? ?? [],
    );
  }
}

// 7. Customer List Pagination Wrapper
class CustomerListData {
  final List<MerchantCustomer> list;
  final int total;
  final int page;
  final int pageSize;

  CustomerListData({
    required this.list,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  factory CustomerListData.fromJson(Map<String, dynamic> json) {
    var rawList = json['list'] as List? ?? [];
    return CustomerListData(
      list: rawList.map((e) => MerchantCustomer.fromJson(e)).toList(),
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      pageSize: json['page_size'] ?? 20,
    );
  }
}
