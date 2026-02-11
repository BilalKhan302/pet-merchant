import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petmerchant/apis/orderApis/merchant_order_apis.dart';
import 'package:petmerchant/apis/services/getIt_locator.dart';
import 'package:petmerchant/models/orderModels/merchant_order_models.dart';

// 1. State Class
class MerchantOrderState {
  final bool isLoading;
  final List<MerchantOrder> orders;
  final MerchantOrder? selectedOrder; // For Detail View
  final int total;
  final int currentPage;
  final int pageSize;
  final OrderStatus selectedStatus;
  final int? selectedType; // service_type_id
  final TimeFilter selectedTime;
  final String searchQuery;
  final String? error;
  final String? successMsg;

  MerchantOrderState({
    this.isLoading = false,
    this.orders = const [],
    this.selectedOrder,
    this.total = 0,
    this.currentPage = 1,
    this.pageSize = 3, // Match the previous UI page size
    this.selectedStatus = OrderStatus.none,
    this.selectedType,
    this.selectedTime = TimeFilter.all,
    this.searchQuery = '',
    this.error,
    this.successMsg,
  });

  MerchantOrderState copyWith({
    bool? isLoading,
    List<MerchantOrder>? orders,
    MerchantOrder? selectedOrder,
    int? total,
    int? currentPage,
    int? pageSize,
    OrderStatus? selectedStatus,
    Object? selectedType = const _Sentinel(),
    TimeFilter? selectedTime,
    String? searchQuery,
    String? error,
    String? successMsg,
  }) {
    return MerchantOrderState(
      isLoading: isLoading ?? this.isLoading,
      orders: orders ?? this.orders,
      selectedOrder: selectedOrder ?? this.selectedOrder,
      total: total ?? this.total,
      currentPage: currentPage ?? this.currentPage,
      pageSize: pageSize ?? this.pageSize,
      selectedStatus: selectedStatus ?? this.selectedStatus,
      selectedType: selectedType is _Sentinel
          ? this.selectedType
          : (selectedType as int?),
      selectedTime: selectedTime ?? this.selectedTime,
      searchQuery: searchQuery ?? this.searchQuery,
      error: error,
      successMsg: successMsg,
    );
  }

  // Local filtering for search (since API doesn't support it)
  List<MerchantOrder> get filteredOrders {
    if (searchQuery.isEmpty) return orders;
    return orders.where((order) {
      return order.orderNo.toLowerCase().contains(searchQuery.toLowerCase()) ||
          order.merchantRemark.toLowerCase().contains(
            searchQuery.toLowerCase(),
          );
    }).toList();
  }

  List<MerchantOrder> get paginatedOrders {
    final filtered = filteredOrders;
    final startIndex = (currentPage - 1) * pageSize;
    if (startIndex >= filtered.length) return [];
    final endIndex = startIndex + pageSize;
    return filtered.sublist(
      startIndex,
      endIndex > filtered.length ? filtered.length : endIndex,
    );
  }

  int get totalPages {
    if (searchQuery.isNotEmpty) {
      return (filteredOrders.length / pageSize).ceil();
    }
    return (total / pageSize).ceil();
  }
}

// 2. Notifier
class MerchantOrderNotifier extends Notifier<MerchantOrderState> {
  late final MerchantOrderRepository _repository;

  @override
  MerchantOrderState build() {
    _repository = getIt<MerchantOrderRepository>();
    Future.microtask(() => fetchOrders());
    return MerchantOrderState(isLoading: true);
  }

  void setStatus(OrderStatus status) {
    state = state.copyWith(selectedStatus: status, currentPage: 1);
    fetchOrders();
  }

  void setType(int? typeId) {
    state = state.copyWith(selectedType: typeId, currentPage: 1);
    fetchOrders();
  }

  void setTime(TimeFilter time) {
    state = state.copyWith(selectedTime: time, currentPage: 1);
    // Note: API doesn't support time filter yet, so this might just be UI state for now
    // or we could implement local filtering if needed.
    // For now let's just update state.
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query, currentPage: 1);
  }

  void setPage(int page) {
    if (page >= 1 && page <= state.totalPages) {
      state = state.copyWith(currentPage: page);
      if (state.searchQuery.isEmpty) {
        fetchOrders(page: page);
      }
    }
  }

  void nextPage() {
    if (state.currentPage < state.totalPages) {
      setPage(state.currentPage + 1);
    }
  }

  void prevPage() {
    if (state.currentPage > 1) {
      setPage(state.currentPage - 1);
    }
  }

  // --- 9.1 Get Order List ---
  Future<void> fetchOrders({int? page}) async {
    final targetPage = page ?? state.currentPage;
    state = state.copyWith(isLoading: true, error: null);
    try {
      // Map enums to API values (1-4 according to spec)
      int? apiStatus;
      switch (state.selectedStatus) {
        case OrderStatus.accepted:
          apiStatus = 1;
          break;
        case OrderStatus.inService:
          apiStatus = 2;
          break;
        case OrderStatus.completed:
          apiStatus = 3;
          break;
        case OrderStatus.settled:
          apiStatus = 4;
          break;
        case OrderStatus.pending:
          apiStatus = 0; // Assuming 0 or another value for pending
          break;
        default:
          apiStatus = null;
      }

      int? apiType = state.selectedType;

      final response = await _repository.getOrders(
        orderStatus: apiStatus,
        serviceType: apiType,
        page: targetPage,
        pageSize: state.pageSize,
      );

      if ((response.success || response.code == 200) && response.data != null) {
        state = state.copyWith(
          isLoading: false,
          orders: response.data!.list,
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

  // --- 9.2 Get Order Details ---
  Future<void> getOrderDetails(int id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.getOrderDetail(id);
      if ((response.success || response.code == 200) && response.data != null) {
        state = state.copyWith(isLoading: false, selectedOrder: response.data);
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 9.3 Update Order Status ---
  Future<void> updateStatus(int id, int status, String remark) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.updateOrderStatus(id, status, remark);
      if (response.success || response.code == 200) {
        // Optimistic Update
        final updatedList = state.orders.map((o) {
          return o.id == id
              ? o.copyWith(orderStatus: status, merchantRemark: remark)
              : o;
        }).toList();

        // Also update selected order if applicable
        MerchantOrder? updatedSelected = state.selectedOrder;
        if (updatedSelected?.id == id) {
          updatedSelected = updatedSelected!.copyWith(
            orderStatus: status,
            merchantRemark: remark,
          );
        }

        state = state.copyWith(
          isLoading: false,
          orders: updatedList,
          selectedOrder: updatedSelected,
          successMsg: "Order Status Updated",
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 9.4 Process Refund ---
  Future<void> processRefund(
    int id,
    String action,
    String reason,
    double amount,
  ) async {
    state = state.copyWith(isLoading: true, error: null, successMsg: null);
    try {
      final response = await _repository.processRefund(
        id,
        action,
        reason,
        amount,
      );
      if (response.success || response.code == 200) {
        state = state.copyWith(
          isLoading: false,
          successMsg: "Refund Request Processed ($action)",
        );
        // Refresh orders to reflect potential status changes
        await fetchOrders(page: state.currentPage);
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void clearMessages() {
    state = state.copyWith(error: null, successMsg: null);
  }
}

// 3. Provider Definition
final merchantOrderProvider =
    NotifierProvider<MerchantOrderNotifier, MerchantOrderState>(() {
      return MerchantOrderNotifier();
    });

class _Sentinel {
  const _Sentinel();
}
