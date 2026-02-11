import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'marketing_models.dart';

class MarketingManagementState {
  final List<Coupon> coupons;
  final List<StoreActivity> activities;

  MarketingManagementState({required this.coupons, required this.activities});

  MarketingManagementState copyWith({
    List<Coupon>? coupons,
    List<StoreActivity>? activities,
  }) {
    return MarketingManagementState(
      coupons: coupons ?? this.coupons,
      activities: activities ?? this.activities,
    );
  }
}

class MarketingManagementNotifier extends Notifier<MarketingManagementState> {
  @override
  MarketingManagementState build() {
    return MarketingManagementState(
      coupons: _mockCoupons,
      activities: _mockActivities,
    );
  }

  static final List<Coupon> _mockCoupons = [
    Coupon(
      id: '1',
      title: 'New customer exclusive coupon',
      description: '¥30 off for every ¥100 spent, only valid for new users.',
      validDate: 'January 1, 2026 to January 31, 2026',
      receivedCount: 128,
      totalCount: 200,
      value: '¥30',
      status: 'mkt_status_progress',
    ),
    Coupon(
      id: '2',
      title: 'Discount coupons',
      description: '¥50 off for every ¥200 spent, valid storewide.',
      validDate: 'January 1, 2026 to January 31, 2026',
      receivedCount: 86,
      totalCount: 150,
      value: '¥50',
      status: 'mkt_status_progress',
    ),
    Coupon(
      id: '3',
      title: 'Discount coupons',
      description: '20% off foster care services',
      validDate: 'January 1, 2026 to January 15, 2026',
      receivedCount: 45,
      totalCount: 100,
      value: '20% off',
      status: 'mkt_status_expired',
    ),
  ];

  static final List<StoreActivity> _mockActivities = [
    StoreActivity(
      id: '1',
      title: 'Spring Festival boarding discounts',
      description:
          'During the Spring Festival, boarding services will be offered at a 20% discount, and a free bathing service will be provided for boarding stays of 7 days or more.',
      validDate: 'January 20, 2026 to February 10, 2026',
      participants: 128,
      conversionRate: 45,
      revenueGrowth: '+25%',
      status: 'mkt_status_progress',
    ),
    StoreActivity(
      id: '2',
      title: 'New customer first order discount',
      description:
          'New users get a ¥50 discount on their first order, regardless of service type.',
      validDate: 'January 1, 2026 to January 31, 2026',
      participants: 86,
      conversionRate: 62,
      revenueGrowth: '+18%',
      status: 'mkt_status_progress',
    ),
    StoreActivity(
      id: '3',
      title: 'Pet Festival Discounts',
      description:
          'During the Pet Festival, get ¥80 off for every ¥300 spent, and ¥150 off for every ¥500 spent.',
      validDate: 'December 20, 2025 to December 31, 2025',
      participants: 156,
      conversionRate: 98,
      revenueGrowth: '+32%',
      status: 'mkt_status_ended',
    ),
  ];
}

final marketingManagementProvider =
    NotifierProvider<MarketingManagementNotifier, MarketingManagementState>(() {
      return MarketingManagementNotifier();
    });
