import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petmerchant/apis/analyticsApis/merchant_analytics_apis.dart';
import 'package:petmerchant/apis/services/getIt_locator.dart';
import 'package:petmerchant/models/analyticsModels/merchant_analytics_models.dart';

// 1. State Class
class MerchantAnalyticsState {
  final bool isLoading;

  // Data Holders
  final AnalyticsDashboard? dashboard;
  final List<ServiceDistribution> serviceDistribution;
  final OrderReportData? orderReports;
  final List<StaffPerformance> staffPerformance;
  final List<TopService> topServices;
  final List<TrendData> trends;
  final RefundStats? refundStats;

  final String? error;

  MerchantAnalyticsState({
    this.isLoading = false,
    this.dashboard,
    this.serviceDistribution = const [],
    this.orderReports,
    this.staffPerformance = const [],
    this.topServices = const [],
    this.trends = const [],
    this.refundStats,
    this.error,
  });

  MerchantAnalyticsState copyWith({
    bool? isLoading,
    AnalyticsDashboard? dashboard,
    List<ServiceDistribution>? serviceDistribution,
    OrderReportData? orderReports,
    List<StaffPerformance>? staffPerformance,
    List<TopService>? topServices,
    List<TrendData>? trends,
    RefundStats? refundStats,
    String? error,
  }) {
    return MerchantAnalyticsState(
      isLoading: isLoading ?? this.isLoading,
      dashboard: dashboard ?? this.dashboard,
      serviceDistribution: serviceDistribution ?? this.serviceDistribution,
      orderReports: orderReports ?? this.orderReports,
      staffPerformance: staffPerformance ?? this.staffPerformance,
      topServices: topServices ?? this.topServices,
      trends: trends ?? this.trends,
      refundStats: refundStats ?? this.refundStats,
      error: error,
    );
  }
}

// 2. Notifier
class MerchantAnalyticsNotifier extends Notifier<MerchantAnalyticsState> {
  late final MerchantAnalyticsRepository _repository;

  @override
  MerchantAnalyticsState build() {
    _repository = getIt<MerchantAnalyticsRepository>();
    return MerchantAnalyticsState();
  }

  // --- 12.1 Dashboard ---
  Future<void> fetchDashboard({String? date}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.getDashboard(date: date);
      if ((response.success || response.code == 200) && response.data != null) {
        state = state.copyWith(isLoading: false, dashboard: response.data);
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 12.2 Service Distribution ---
  Future<void> fetchServiceDistribution(String start, String end) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.getServiceDistribution(
        startDate: start,
        endDate: end,
      );
      if (response.success || response.code == 200) {
        state = state.copyWith(
          isLoading: false,
          serviceDistribution: response.data ?? [],
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 12.3 Order Reports ---
  Future<void> fetchOrderReports(
    String start,
    String end, {
    int page = 1,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.getOrderReports(
        startDate: start,
        endDate: end,
        page: page,
      );
      if ((response.success || response.code == 200) && response.data != null) {
        state = state.copyWith(isLoading: false, orderReports: response.data);
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 12.4 Staff Performance ---
  Future<void> fetchStaffPerformance(String start, String end) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.getStaffPerformance(
        startDate: start,
        endDate: end,
      );
      if (response.success || response.code == 200) {
        state = state.copyWith(
          isLoading: false,
          staffPerformance: response.data ?? [],
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 12.5 Top Services ---
  Future<void> fetchTopServices(
    String start,
    String end, {
    int limit = 10,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.getTopServices(
        startDate: start,
        endDate: end,
        limit: limit,
      );
      if (response.success || response.code == 200) {
        state = state.copyWith(
          isLoading: false,
          topServices: response.data ?? [],
        );
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 12.6 Trends ---
  Future<void> fetchTrends(
    String start,
    String end, {
    String period = 'daily',
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.getTrendAnalysis(
        startDate: start,
        endDate: end,
        periodType: period,
      );
      if (response.success || response.code == 200) {
        state = state.copyWith(isLoading: false, trends: response.data ?? []);
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // --- 12.7 Refund Stats ---
  Future<void> fetchRefundStats(String start, String end) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repository.getRefundStats(
        startDate: start,
        endDate: end,
      );
      if ((response.success || response.code == 200) && response.data != null) {
        state = state.copyWith(isLoading: false, refundStats: response.data);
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
final merchantAnalyticsProvider =
    NotifierProvider<MerchantAnalyticsNotifier, MerchantAnalyticsState>(() {
      return MerchantAnalyticsNotifier();
    });
