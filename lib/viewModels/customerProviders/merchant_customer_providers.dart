import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petmerchant/apis/customerAPis/merchant_customer_apis.dart';
import 'package:petmerchant/apis/services/getIt_locator.dart';
import 'package:petmerchant/models/customerModels/merchant_customer_models.dart';

// 1. State Class
class MerchantCustomerState {
  final bool isLoading;
  final List<MerchantCustomer> customers;
  final int total;
  final int currentPage;

  // Detail Views
  final CustomerDetailResponse? selectedCustomerDetail;
  final PetDetailResponse? selectedPetDetail;
  final ConsumptionData? selectedConsumption;

  final String? error;

  MerchantCustomerState({
    this.isLoading = false,
    this.customers = const [],
    this.total = 0,
    this.currentPage = 1,
    this.selectedCustomerDetail,
    this.selectedPetDetail,
    this.selectedConsumption,
    this.error,
  });

  MerchantCustomerState copyWith({
    bool? isLoading,
    List<MerchantCustomer>? customers,
    int? total,
    int? currentPage,
    CustomerDetailResponse? selectedCustomerDetail,
    PetDetailResponse? selectedPetDetail,
    ConsumptionData? selectedConsumption,
    String? error,
  }) {
    return MerchantCustomerState(
      isLoading: isLoading ?? this.isLoading,
      customers: customers ?? this.customers,
      total: total ?? this.total,
      currentPage: currentPage ?? this.currentPage,
      selectedCustomerDetail:
          selectedCustomerDetail ?? this.selectedCustomerDetail,
      selectedPetDetail: selectedPetDetail ?? this.selectedPetDetail,
      selectedConsumption: selectedConsumption ?? this.selectedConsumption,
      error: error,
    );
  }
}

// 2. Notifier
class MerchantCustomerNotifier extends Notifier<MerchantCustomerState> {
  late final MerchantCustomerRepository _repository;

  @override
  MerchantCustomerState build() {
    _repository = getIt<MerchantCustomerRepository>();
    Future.microtask(() => fetchCustomers());
    return MerchantCustomerState(isLoading: true);
  }

  // --- 11.1 Get Customer List ---
  Future<void> fetchCustomers({String? label, int page = 1}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.getCustomerList(
        label: label,
        page: page,
      );
      if ((response.success || response.code == 200) && response.data != null) {
        state = state.copyWith(
          isLoading: false,
          customers: response.data!.list,
          total: response.data!.total,
          currentPage: response.data!.page,
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 11.2 Get Customer Details ---
  Future<void> getCustomerDetails(int id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.getCustomerDetail(id);
      if ((response.success || response.code == 200) && response.data != null) {
        state = state.copyWith(
          isLoading: false,
          selectedCustomerDetail: response.data,
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 11.3 Get Pet Details ---
  Future<void> getPetDetails(int id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.getPetDetail(id);
      if ((response.success || response.code == 200) && response.data != null) {
        state = state.copyWith(
          isLoading: false,
          selectedPetDetail: response.data,
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 11.4 Get Consumption Records ---
  Future<void> getConsumptionRecords(int customerId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.getConsumptionRecords(customerId);
      if ((response.success || response.code == 200) && response.data != null) {
        state = state.copyWith(
          isLoading: false,
          selectedConsumption: response.data,
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

// 3. Provider Definition
final merchantCustomerProvider =
    NotifierProvider<MerchantCustomerNotifier, MerchantCustomerState>(() {
      return MerchantCustomerNotifier();
    });
