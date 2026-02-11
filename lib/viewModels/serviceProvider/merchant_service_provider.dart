import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petmerchant/apis/services/getIt_locator.dart';
import 'package:petmerchant/apis/servicesApis/merchant_services_apis.dart';
import 'package:petmerchant/models/serviceModels/merchant_service_models.dart';
import 'package:petmerchant/viewModels/mediaUploadProvider/oss_upload_provider.dart';

// 1. State Class
class MerchantServiceState {
  final bool isLoading;
  final List<MerchantServiceItem> services;
  final List<PublicServiceCategory> categories;
  final String? error;
  final String? successMsg;
  final int? selectedServiceTypeId;
  final String searchQuery;
  final int currentPage;
  final int pageSize;

  MerchantServiceState({
    this.isLoading = false,
    this.services = const [],
    this.categories = const [],
    this.error,
    this.successMsg,
    this.selectedServiceTypeId,
    this.searchQuery = '',
    this.currentPage = 1,
    this.pageSize = 10,
  });

  MerchantServiceState copyWith({
    bool? isLoading,
    List<MerchantServiceItem>? services,
    List<PublicServiceCategory>? categories,
    String? error,
    String? successMsg,
    int? selectedServiceTypeId,
    bool resetCategory = false,
    String? searchQuery,
    int? currentPage,
    int? pageSize,
  }) {
    return MerchantServiceState(
      isLoading: isLoading ?? this.isLoading,
      services: services ?? this.services,
      categories: categories ?? this.categories,
      error: error,
      successMsg: successMsg,
      selectedServiceTypeId: resetCategory
          ? selectedServiceTypeId
          : (selectedServiceTypeId ?? this.selectedServiceTypeId),
      searchQuery: searchQuery ?? this.searchQuery,
      currentPage: currentPage ?? this.currentPage,
      pageSize: pageSize ?? this.pageSize,
    );
  }

  List<MerchantServiceItem> get filteredServices {
    return services.where((service) {
      final categoryMatch =
          selectedServiceTypeId == null ||
          service.serviceTypeId == selectedServiceTypeId;
      final searchMatch =
          searchQuery.isEmpty ||
          service.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
          service.description.toLowerCase().contains(searchQuery.toLowerCase());

      return categoryMatch && searchMatch;
    }).toList();
  }

  List<MerchantServiceItem> get paginatedServices {
    final filtered = filteredServices;
    final startIndex = (currentPage - 1) * pageSize;
    if (startIndex >= filtered.length) return [];
    final endIndex = startIndex + pageSize;
    return filtered.sublist(
      startIndex,
      endIndex > filtered.length ? filtered.length : endIndex,
    );
  }

  int get totalPages {
    return (filteredServices.length / pageSize).ceil();
  }
}

// 2. Notifier
class MerchantServiceNotifier extends Notifier<MerchantServiceState> {
  late final MerchantServiceRepository _repository;

  @override
  MerchantServiceState build() {
    _repository = getIt<MerchantServiceRepository>();
    Future.microtask(() => refreshAll());
    return MerchantServiceState(isLoading: true);
  }

  Future<void> refreshAll() async {
    await Future.wait([fetchCategories(), fetchServices()]);
  }

  void setCategory(int? typeId) {
    state = state.copyWith(
      selectedServiceTypeId: typeId,
      resetCategory: true,
      currentPage: 1,
    );
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query, currentPage: 1);
  }

  void setPage(int page) {
    if (page >= 1 && page <= state.totalPages) {
      state = state.copyWith(currentPage: page);
    }
  }

  void nextPage() {
    if (state.currentPage < state.totalPages) {
      state = state.copyWith(currentPage: state.currentPage + 1);
    }
  }

  void prevPage() {
    if (state.currentPage > 1) {
      state = state.copyWith(currentPage: state.currentPage - 1);
    }
  }

  // --- 6.0 Get Public Categories ---
  Future<void> fetchCategories() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.getPublicServiceCategories();
      if ((response.success || response.code == 200) && response.data != null) {
        state = state.copyWith(isLoading: false, categories: response.data!);
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 6.1 Get Service List ---
  Future<void> fetchServices() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.getServices();
      if ((response.success || response.code == 200) && response.data != null) {
        state = state.copyWith(isLoading: false, services: response.data!);
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 6.2 Create Service ---
  Future<void> createService(MerchantServiceItem item) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.createService(item);
      if (response.success || response.code == 200) {
        state = state.copyWith(successMsg: "Service Created Successfully");
        await fetchServices(); // Refresh list from server
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 6.2.1 Create Service with File Image ---
  Future<void> createServiceWithFile(
    MerchantServiceItem item,
    File? imageFile,
  ) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      String imageUrl = item.imageUrl;
      if (imageFile != null) {
        final uploadNotifier = ref.read(ossUploadProvider.notifier);
        final url = await uploadNotifier.uploadFile(
          imageFile,
          directory: "services",
        );
        if (url != null) {
          imageUrl = url;
        } else {
          final uploadState = ref.read(ossUploadProvider);
          state = state.copyWith(isLoading: false, error: uploadState.error);
          return;
        }
      }

      await createService(item.copyWith(imageUrl: imageUrl));
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 6.3 Update Service ---
  Future<void> updateService(int id, Map<String, dynamic> updates) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.updateService(id, updates);
      if (response.success || response.code == 200) {
        state = state.copyWith(successMsg: "Service Updated Successfully");
        await fetchServices(); // Refresh list to ensure data integrity
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 6.3.1 Update Service with File Image ---
  Future<void> updateServiceWithFile(
    int id,
    Map<String, dynamic> updates,
    File? imageFile,
  ) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      if (imageFile != null) {
        final uploadNotifier = ref.read(ossUploadProvider.notifier);
        final url = await uploadNotifier.uploadFile(
          imageFile,
          directory: "services",
        );
        if (url != null) {
          updates['image_url'] = url;
        } else {
          final uploadState = ref.read(ossUploadProvider);
          state = state.copyWith(isLoading: false, error: uploadState.error);
          return;
        }
      }

      await updateService(id, updates);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 6.4 Delete Service ---
  Future<void> deleteService(int id) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.deleteService(id);
      if (response.success || response.code == 200) {
        state = state.copyWith(successMsg: "Service Deleted Successfully");
        await fetchServices();
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 6.5 Update Service Status ---
  Future<void> updateStatus(int id, int status) async {
    state = state.copyWith(error: null, successMsg: null);
    try {
      final response = await _repository.updateServiceStatus(id, status);
      if (response.success || response.code == 200) {
        state = state.copyWith(successMsg: "Status Updated");
        await fetchServices();
      } else {
        state = state.copyWith(error: response.message);
      }
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  void clearMessages() {
    state = state.copyWith(error: null, successMsg: null);
  }
}

// 3. Provider Definition
final merchantServiceProvider =
    NotifierProvider<MerchantServiceNotifier, MerchantServiceState>(() {
      return MerchantServiceNotifier();
    });
