import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../viewModels/orderProvider/merchant_order_providers.dart';
import '../../models/orderModels/merchant_order_models.dart';
import '../../viewModels/languageProvider/language_provider.dart';
import '../../widgets/orderWidgets/filter_chip_group.dart';
import '../../widgets/orderWidgets/order_card.dart';
import '../../widgets/orderWidgets/pagination_bar.dart';
import '../../viewModels/serviceProvider/merchant_service_provider.dart';
import '../../constants/colors.dart';

class OrderScreen extends ConsumerWidget {
  const OrderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(merchantOrderProvider);
    final notifier = ref.read(merchantOrderProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.backgroundScaffoldLight,
      appBar: AppBar(
        title: Text(
          ref.tr('order_mgmt_title'),
          style: TextStyle(
            color: Colors.white,
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.mainBgGradient),
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchAndFilters(context, ref, state, notifier),
          Expanded(child: _buildOrderList(context, ref, state, notifier)),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters(
    BuildContext context,
    WidgetRef ref,
    MerchantOrderState state,
    MerchantOrderNotifier notifier,
  ) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24.r),
          bottomRight: Radius.circular(24.r),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: TextField(
              onChanged: (value) => notifier.setSearchQuery(value),
              decoration: InputDecoration(
                hintText: ref.tr('order_search_hint'),
                hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14.sp),
                border: InputBorder.none,
                icon: Icon(Icons.search, color: Colors.grey[400], size: 20.sp),
              ),
            ),
          ),
          SizedBox(height: 16.h),
          _buildFilterRow(
            ref.tr('order_status_label'),
            FilterChipGroup<OrderStatus>(
              items: [
                FilterItem(
                  label: ref.tr('filter_all'),
                  value: OrderStatus.none,
                ),
                FilterItem(
                  label: ref.tr('status_pending'),
                  value: OrderStatus.pending,
                ),
                FilterItem(
                  label: ref.tr('status_accepted'),
                  value: OrderStatus.accepted,
                ),
                FilterItem(
                  label: ref.tr('status_in_progress'),
                  value: OrderStatus.inService,
                ),
                FilterItem(
                  label: ref.tr('status_completed'),
                  value: OrderStatus.completed,
                ),
                FilterItem(
                  label: ref.tr('status_settled'),
                  value: OrderStatus.settled,
                ),
                FilterItem(
                  label: ref.tr('status_cancelled'),
                  value: OrderStatus.cancelled,
                ),
              ],
              selectedValue: state.selectedStatus,
              onSelected: (val) => notifier.setStatus(val),
            ),
          ),
          SizedBox(height: 12.h),
          _buildFilterRow(
            ref.tr('order_service_type_label'),
            FilterChipGroup<int?>(
              items: [
                FilterItem(label: ref.tr('filter_all'), value: null),
                ...ref.watch(merchantServiceProvider).categories.map((c) {
                  return FilterItem(label: c.label, value: c.id);
                }).toList(),
              ],
              selectedValue: state.selectedType,
              onSelected: (val) => notifier.setType(val),
            ),
          ),
          SizedBox(height: 12.h),
          _buildFilterRow(
            ref.tr('order_time_filter_label'),
            FilterChipGroup<TimeFilter>(
              items: [
                FilterItem(label: ref.tr('filter_all'), value: TimeFilter.all),
                FilterItem(
                  label: ref.tr('time_today'),
                  value: TimeFilter.today,
                ),
                FilterItem(
                  label: ref.tr('time_yesterday'),
                  value: TimeFilter.yesterday,
                ),
                FilterItem(
                  label: ref.tr('time_past_7'),
                  value: TimeFilter.past7,
                ),
                FilterItem(
                  label: ref.tr('time_past_30'),
                  value: TimeFilter.past30,
                ),
                FilterItem(
                  label: ref.tr('time_custom'),
                  value: TimeFilter.custom,
                ),
              ],
              selectedValue: state.selectedTime,
              onSelected: (val) => notifier.setTime(val),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterRow(String label, Widget filterWidget) {
    return Row(
      children: [
        SizedBox(
          width: 80.w,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(child: filterWidget),
      ],
    );
  }

  Widget _buildOrderList(
    BuildContext context,
    WidgetRef ref,
    MerchantOrderState state,
    MerchantOrderNotifier notifier,
  ) {
    final orders = state.paginatedOrders;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.all(16.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                ref.tr('order_list_title'),
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Row(
                children: [
                  _buildHeaderButton(
                    ref.tr('order_batch_ops'),
                    Colors.grey[100]!,
                    Colors.grey[700]!,
                  ),
                  SizedBox(width: 8.w),
                  _buildHeaderButton(
                    ref.tr('order_export'),
                    AppColors.primary,
                    Colors.white,
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: state.isLoading && orders.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  itemCount: orders.length + 1,
                  itemBuilder: (context, index) {
                    if (index == orders.length) {
                      return PaginationBar(
                        currentPage: state.currentPage,
                        totalPages: state.totalPages,
                        onPrevious: () => notifier.prevPage(),
                        onNext: () => notifier.nextPage(),
                        onPageSelected: (page) => notifier.setPage(page),
                        prevLabel: ref.tr('order_page_prev'),
                        nextLabel: ref.tr('order_page_next'),
                      );
                    }
                    return OrderCard(order: orders[index], ref: ref);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildHeaderButton(String label, Color bgColor, Color textColor) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 13.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
