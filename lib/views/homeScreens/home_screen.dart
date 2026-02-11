import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dart:io';
import '../storeScreens/store_management_screen.dart';
import '../userScreens/user_management_screen.dart';
import '../marketingScreens/marketing_management_screen.dart';
import '../financialScreens/financial_management_screen.dart';
import '../../constants/colors.dart';
import '../../viewModels/languageProvider/language_provider.dart';
import '../../widgets/homeWidgets/stat_card.dart';
import '../../widgets/homeWidgets/quick_op_item.dart';

import '../profileScreens/merchant_profile_screen.dart';
import '../../viewModels/authProvider/merchant_profile_provider.dart';
import '../../viewModels/orderProvider/merchant_order_providers.dart';
import '../../viewModels/analyticsProvider/merchant_analytics_provider.dart';
import '../../widgets/homeWidgets/simple_order_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch data on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(merchantAnalyticsProvider.notifier).fetchDashboard();
      ref.read(merchantOrderProvider.notifier).fetchOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Watch profile to show avatar if needed
    final profileState = ref.watch(merchantProfileProvider);
    final analyticsState = ref.watch(merchantAnalyticsProvider);
    final avatar = profileState.profile?.avatar;

    return Scaffold(
      backgroundColor: AppColors.backgroundScaffoldLight,
      body: CustomScrollView(
        slivers: [
          _buildHeader(context, avatar),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle(ref.tr('home_data_overview')),
                  _buildDataOverview(context, analyticsState),
                  SizedBox(height: 24.h),
                  _buildSectionTitle(ref.tr('home_quick_operation')),
                  _buildQuickOperation(context),
                  SizedBox(height: 24.h),
                  _buildRecentOrders(context),
                  SizedBox(height: 40.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String? avatar) {
    return SliverAppBar(
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      expandedHeight: 60.h,
      collapsedHeight: 60.h,
      toolbarHeight: 60.h,
      floating: false,
      pinned: true,
      backgroundColor: Colors.transparent,
      centerTitle: true,
      title: Text(
        ref.tr('home_title'),
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Colors.white,
          fontSize: 18.sp,
          fontWeight: FontWeight.bold,
          height: 1.1,
        ),
      ),
      leading: Padding(
        padding: EdgeInsets.only(left: 12.w),
        child: Icon(Icons.store, color: Colors.white, size: 28.sp),
      ),
      actions: [
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const MerchantProfileScreen(),
              ),
            );
          },
          child: Padding(
            padding: EdgeInsets.only(right: 12.w),
            child: Container(
              padding: EdgeInsets.all(2.w), // Smaller padding for avatar
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.5),
                  width: 1.w,
                ),
              ),
              child: ClipOval(
                child: avatar != null && avatar.isNotEmpty
                    ? (avatar.startsWith('http')
                          ? Image.network(
                              avatar,
                              width: 32.w,
                              height: 32.w,
                              fit: BoxFit.cover,
                            )
                          : Image.file(
                              File(avatar),
                              width: 32.w,
                              height: 32.w,
                              fit: BoxFit.cover,
                            ))
                    : Icon(Icons.person, color: Colors.white, size: 20.sp),
              ),
            ),
          ),
        ),
      ],
      flexibleSpace: Container(
        decoration: const BoxDecoration(gradient: AppColors.mainBgGradient),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Container(
      decoration: BoxDecoration(color: Colors.white),
      padding: EdgeInsets.all(16.h),
      child: Row(
        children: [
          Container(
            width: 4.w,
            height: 14.h,
            decoration: BoxDecoration(
              color: AppColors.merchantThemeColor,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            title,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataOverview(
    BuildContext context,
    MerchantAnalyticsState analyticsState,
  ) {
    final dashboard = analyticsState.dashboard;

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16.h,
      crossAxisSpacing: 16.w,
      childAspectRatio: 1.1,
      children: [
        StatCard(
          title: ref.tr('home_today_orders'),
          value: dashboard?.orderCount.toString() ?? '0',
          trend: '12.5%', // Keep static or handle from model if added
          icon: Icons.shopping_cart,
          iconColor: AppColors.merchantThemeColor,
          iconBgColor: Colors.red[50]!,
        ),
        StatCard(
          title: ref.tr('home_today_revenue'),
          value: '¥${dashboard?.orderAmount.toStringAsFixed(2) ?? '0.00'}',
          trend: '8.3%',
          icon: Icons.account_balance_wallet,
          iconColor: Colors.orange[700]!,
          iconBgColor: Colors.orange[50]!,
        ),
        StatCard(
          title: ref.tr('home_new_users'),
          value: dashboard?.customerCount.toString() ?? '0',
          trend: '5.2%',
          icon: Icons.person_add,
          iconColor: Colors.blue[700]!,
          iconBgColor: Colors.blue[50]!,
        ),
        StatCard(
          title: ref.tr('home_service_completed'),
          value: dashboard?.serviceCount.toString() ?? '0',
          trend: '10.8%',
          icon: Icons.check_circle,
          iconColor: Colors.green[700]!,
          iconBgColor: Colors.green[50]!,
        ),
      ],
    );
  }

  Widget _buildQuickOperation(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16.h,
      crossAxisSpacing: 16.w,
      childAspectRatio: 1.2,
      children: [
        QuickOpItem(
          title: ref.tr('home_store_mgt'),
          icon: Icons.storefront,
          iconColor: Colors.red[700]!,
          iconBgColor: Colors.red[50]!,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const StoreManagementScreen(),
              ),
            );
          },
        ),
        QuickOpItem(
          title: ref.tr('home_user_mgt'),
          icon: Icons.people,
          iconColor: Colors.orange[700]!,
          iconBgColor: Colors.orange[50]!,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const UserManagementScreen(),
              ),
            );
          },
        ),
        QuickOpItem(
          title: ref.tr('home_marketing'),
          icon: Icons.campaign,
          iconColor: Colors.green[700]!,
          iconBgColor: Colors.green[50]!,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const MarketingManagementScreen(),
              ),
            );
          },
        ),
        QuickOpItem(
          title: ref.tr('home_finance'),
          icon: Icons.account_balance_wallet,
          iconColor: Colors.teal[700]!,
          iconBgColor: Colors.teal[50]!,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const FinancialManagementScreen(),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildRecentOrders(BuildContext context) {
    final orderState = ref.watch(merchantOrderProvider);
    final orders = orderState.orders;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(ref.tr('home_recent_orders')),
        SizedBox(height: 16.h),
        if (orders.isEmpty && !orderState.isLoading)
          Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 20.h),
              child: Text(
                'No recent orders',
                style: TextStyle(color: Colors.grey, fontSize: 14.sp),
              ),
            ),
          )
        else
          ...orders.take(5).map((order) => SimpleOrderCard(order: order)),
      ],
    );
  }
}
