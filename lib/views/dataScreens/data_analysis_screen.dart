import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../constants/colors.dart';
import 'package:petmerchant/widgets/analysisWidgets/detailed_report_table.dart';
import 'package:petmerchant/widgets/analysisWidgets/revenue_trend_chart.dart';
import 'package:petmerchant/widgets/analysisWidgets/service_share_chart.dart';
import 'package:intl/intl.dart';
import '../../viewModels/analyticsProvider/merchant_analytics_provider.dart';
import '../../viewModels/languageProvider/language_provider.dart';
import '../../widgets/analysisWidgets/analysis_summary_card.dart';
import '../../widgets/analysisWidgets/analysis_chart_container.dart';

class DataAnalysisScreen extends ConsumerStatefulWidget {
  const DataAnalysisScreen({super.key});

  @override
  ConsumerState<DataAnalysisScreen> createState() => _DataAnalysisScreenState();
}

class _DataAnalysisScreenState extends ConsumerState<DataAnalysisScreen> {
  String selectedTimeFilter = 'data_today';
  String serviceShareFilter = 'data_chart_this_month';
  String revenueTrendFilter = 'data_chart_past_7';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshData();
    });
  }

  void _refreshData() {
    final now = DateTime.now();
    final sevenDaysAgo = now.subtract(const Duration(days: 7));
    final startDate = DateFormat('yyyy-MM-dd').format(sevenDaysAgo);
    final endDate = DateFormat('yyyy-MM-dd').format(now);

    final notifier = ref.read(merchantAnalyticsProvider.notifier);

    notifier.fetchDashboard();
    notifier.fetchServiceDistribution(startDate, endDate);
    notifier.fetchTrends(startDate, endDate);
    notifier.fetchOrderReports(startDate, endDate);
    notifier.fetchStaffPerformance(startDate, endDate);
  }

  @override
  Widget build(BuildContext context) {
    final analyticsState = ref.watch(merchantAnalyticsProvider);
    final dashboard = analyticsState.dashboard;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        title: Text(
          ref.tr('data_title'),
          style: TextStyle(
            color: const Color(0xFF2D3436),
            fontWeight: FontWeight.bold,
            fontSize: 24.sp,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedTimeFilter,
                icon: const Icon(
                  Icons.keyboard_arrow_down,
                  color: Color(0xFF2D3436),
                ),
                onChanged: (String? newValue) {
                  setState(() {
                    selectedTimeFilter = newValue!;
                  });
                },
                items: ['data_today', 'data_yesterday']
                    .map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(
                          ref.tr(value),
                          style: TextStyle(fontSize: 14.sp),
                        ),
                      );
                    })
                    .toList(),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          children: [
            AnalysisSummaryCard(
              titleKey: 'data_turnover',
              value: '¥${dashboard?.orderAmount.toStringAsFixed(2) ?? '0.00'}',
              trendValue: '12.5',
              isTrendUp: true,
              icon: Icons.currency_yuan,
              iconColor: Colors.blue,
              iconBgColor: Colors.blue.withOpacity(0.1),
            ),
            SizedBox(height: 16.h),
            AnalysisSummaryCard(
              titleKey: 'data_orders_total',
              value: dashboard?.orderCount.toString() ?? '0',
              trendValue: '8.2',
              isTrendUp: true,
              icon: Icons.assignment,
              iconColor: Colors.orange,
              iconBgColor: Colors.orange.withOpacity(0.1),
            ),
            SizedBox(height: 16.h),
            AnalysisSummaryCard(
              titleKey: 'data_avg_order_value',
              value:
                  '¥${dashboard?.avgOrderValue.toStringAsFixed(2) ?? '0.00'}',
              trendValue: '3.8',
              isTrendUp: true,
              icon: Icons.payments,
              iconColor: Colors.green,
              iconBgColor: Colors.green.withOpacity(0.1),
            ),
            SizedBox(height: 16.h),
            AnalysisSummaryCard(
              titleKey: 'data_new_users',
              value: dashboard?.customerCount.toString() ?? '0',
              trendValue: '2.1',
              isTrendUp: false,
              icon: Icons.people,
              iconColor: AppColors.primary,
              iconBgColor: AppColors.primary.withOpacity(0.1),
            ),
            SizedBox(height: 24.h),
            AnalysisChartContainer(
              titleKey: 'data_service_share',
              filterValue: serviceShareFilter,
              filterOptions: const ['data_chart_this_month'],
              onFilterChanged: (val) =>
                  setState(() => serviceShareFilter = val!),
              child: const ServiceShareChart(),
            ),
            SizedBox(height: 24.h),
            AnalysisChartContainer(
              titleKey: 'data_revenue_trend',
              filterValue: revenueTrendFilter,
              filterOptions: const ['data_chart_past_7'],
              onFilterChanged: (val) =>
                  setState(() => revenueTrendFilter = val!),
              child: const RevenueTrendChart(),
            ),
            SizedBox(height: 24.h),
            const DetailedReportTable(),
            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }
}
