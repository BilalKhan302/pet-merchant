import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../viewModels/languageProvider/language_provider.dart';
import '../../viewModels/analyticsProvider/merchant_analytics_provider.dart';

class DetailedReportTable extends ConsumerStatefulWidget {
  const DetailedReportTable({super.key});

  @override
  ConsumerState<DetailedReportTable> createState() =>
      _DetailedReportTableState();
}

class _DetailedReportTableState extends ConsumerState<DetailedReportTable>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final analyticsState = ref.watch(merchantAnalyticsProvider);

    return Container(
      padding: EdgeInsets.symmetric(vertical: 20.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  ref.tr('data_detailed_report'),
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF2D3436),
                  ),
                ),
                Row(
                  children: [
                    TextButton(
                      onPressed: () {},
                      child: Text(
                        ref.tr('data_btn_export'),
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    ElevatedButton(
                      onPressed: () {
                        // Trigger refresh logic if needed
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 8.h,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                      child: Text(
                        ref.tr('data_btn_refresh'),
                        style: TextStyle(fontSize: 12.sp),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),
          TabBar(
            dividerColor: Colors.transparent,
            controller: _tabController,
            isScrollable: true,
            labelColor: const Color(0xFF2D3436),
            unselectedLabelColor: Colors.grey,
            indicatorColor: AppColors.primary,
            indicatorSize: TabBarIndicatorSize.label,
            labelStyle: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
            unselectedLabelStyle: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w400,
            ),
            tabs: [
              Tab(text: ref.tr('data_tab_order')),
              Tab(text: ref.tr('data_tab_employee')),
              Tab(text: ref.tr('data_tab_sales')),
              Tab(text: ref.tr('data_tab_refund')),
            ],
          ),
          SizedBox(height: 10.h),
          SizedBox(
            height: 380.h, // Increased height for more rows
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildOrderReportTable(analyticsState),
                _buildEmployeePerformanceTable(analyticsState),
                _buildPlaceholderTable(),
                _buildPlaceholderTable(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderReportTable(MerchantAnalyticsState state) {
    final list = state.orderReports?.list ?? [];
    if (list.isEmpty) return _buildEmptyState();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SingleChildScrollView(
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(Colors.grey[50]!),
          columns: [
            DataColumn(
              label: Text(ref.tr('data_col_date'), style: _headerStyle()),
            ),
            DataColumn(
              label: Text(ref.tr('data_col_orders'), style: _headerStyle()),
            ),
            DataColumn(
              label: Text(ref.tr('data_col_revenue'), style: _headerStyle()),
            ),
          ],
          rows: list.map((item) {
            return DataRow(
              cells: [
                DataCell(Text(item.date, style: _cellStyle())),
                DataCell(
                  Text(item.totalOrders.toString(), style: _cellStyle()),
                ),
                DataCell(
                  Text(
                    '¥${item.totalIncome.toStringAsFixed(2)}',
                    style: _cellStyle(),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildEmployeePerformanceTable(MerchantAnalyticsState state) {
    final list = state.staffPerformance;
    if (list.isEmpty) return _buildEmptyState();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SingleChildScrollView(
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(Colors.grey[50]!),
          columns: [
            const DataColumn(
              label: Text(
                'Staff',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const DataColumn(
              label: Text(
                'Services',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const DataColumn(
              label: Text(
                'Sales',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const DataColumn(
              label: Text(
                'Rating',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
          rows: list.map((item) {
            return DataRow(
              cells: [
                DataCell(Text(item.staffName, style: _cellStyle())),
                DataCell(
                  Text(item.serviceCount.toString(), style: _cellStyle()),
                ),
                DataCell(
                  Text(
                    '¥${item.totalSales.toStringAsFixed(2)}',
                    style: _cellStyle(),
                  ),
                ),
                DataCell(
                  Row(
                    children: [
                      Icon(Icons.star, color: Colors.amber, size: 14.sp),
                      SizedBox(width: 4.w),
                      Text(item.rating.toStringAsFixed(1), style: _cellStyle()),
                    ],
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildPlaceholderTable() {
    return _buildEmptyState();
  }

  Widget _buildEmptyState() {
    return Center(
      child: Text(
        'No data available',
        style: TextStyle(color: Colors.grey, fontSize: 14.sp),
      ),
    );
  }

  TextStyle _headerStyle() => TextStyle(
    fontSize: 13.sp,
    fontWeight: FontWeight.bold,
    color: const Color(0xFF2D3436),
  );
  TextStyle _cellStyle() => TextStyle(fontSize: 13.sp, color: Colors.grey[700]);
}
