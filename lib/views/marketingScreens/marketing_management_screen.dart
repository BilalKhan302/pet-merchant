import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petmerchant/viewModels/languageProvider/language_provider.dart';
import 'tabs/coupon_management_tab.dart';
import 'tabs/activity_management_tab.dart';

class MarketingManagementScreen extends ConsumerStatefulWidget {
  const MarketingManagementScreen({super.key});

  @override
  ConsumerState<MarketingManagementScreen> createState() =>
      _MarketingManagementScreenState();
}

class _MarketingManagementScreenState
    extends ConsumerState<MarketingManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(
          ref.tr('mkt_title'),
          style: TextStyle(
            color: const Color(0xFF2D3436),
            fontWeight: FontWeight.bold,
            fontSize: 22.sp,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF2D3436)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: TabBar(
              tabAlignment: TabAlignment.start,
              dividerColor: Colors.transparent,
              controller: _tabController,
              isScrollable: true,
              labelColor: const Color(0xFF2D3436),
              unselectedLabelColor: Colors.grey,
              indicatorColor: const Color(0xFF3498DB),
              indicatorSize: TabBarIndicatorSize.label,
              labelStyle: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w400,
              ),
              tabs: [
                Tab(text: ref.tr('mkt_tab_coupon')),
                Tab(text: ref.tr('mkt_tab_activity')),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                const CouponManagementTab(),
                const ActivityManagementTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
