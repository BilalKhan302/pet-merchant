import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petmerchant/viewModels/languageProvider/language_provider.dart';
import '../../viewModels/financialProvider/financial_management_provider.dart';
import '../../widgets/financialWidgets/account_overview_card.dart';
import 'tabs/billing_management_tab.dart';
import 'tabs/withdrawal_management_tab.dart';

class FinancialManagementScreen extends ConsumerStatefulWidget {
  const FinancialManagementScreen({super.key});

  @override
  ConsumerState<FinancialManagementScreen> createState() =>
      _FinancialManagementScreenState();
}

class _FinancialManagementScreenState
    extends ConsumerState<FinancialManagementScreen>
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
    final state = ref.watch(financialManagementProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(
          ref.tr('fin_title'),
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
          AccountOverviewCard(summary: state.summary),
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
                Tab(text: ref.tr('fin_tab_billing')),
                Tab(text: ref.tr('fin_tab_withdraw')),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                const BillingManagementTab(),
                const WithdrawalManagementTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
