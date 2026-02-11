import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../viewModels/serviceProvider/merchant_service_provider.dart';
import '../../viewModels/languageProvider/language_provider.dart';
import '../../widgets/orderWidgets/filter_chip_group.dart';
import '../../widgets/orderWidgets/pagination_bar.dart';
import '../../widgets/serveWidgets/service_card.dart';
import '../../constants/colors.dart';
import '../storeScreens/service_edit_screen.dart';

class ServeScreen extends ConsumerWidget {
  const ServeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(merchantServiceProvider);
    final notifier = ref.read(merchantServiceProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.backgroundScaffoldLight,
      appBar: AppBar(
        title: Text(
          ref.tr('serve_title'),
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
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ServiceEditScreen(),
                ),
              );
            },
            child: Text(
              ref.tr('serve_add_btn'),
              style: TextStyle(color: Colors.white, fontSize: 14.sp),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchAndCategories(context, ref, state, notifier),
          Expanded(child: _buildServiceList(context, ref, state, notifier)),
        ],
      ),
    );
  }

  Widget _buildSearchAndCategories(
    BuildContext context,
    WidgetRef ref,
    MerchantServiceState state,
    MerchantServiceNotifier notifier,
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
            ref.tr('serve_categories_label'),
            FilterChipGroup<int?>(
              items: [
                FilterItem(label: ref.tr('filter_all'), value: null),
                ...state.categories.map((c) {
                  return FilterItem(label: c.label, value: c.id);
                }).toList(),
              ],
              selectedValue: state.selectedServiceTypeId,
              onSelected: (val) => notifier.setCategory(val),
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

  Widget _buildServiceList(
    BuildContext context,
    WidgetRef ref,
    MerchantServiceState state,
    MerchantServiceNotifier notifier,
  ) {
    final services = state.paginatedServices;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.all(16.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                ref.tr('serve_list_title'),
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Row(
                children: [
                  _buildHeaderButton(
                    ref.tr('serve_batch_ops'),
                    Colors.grey[100]!,
                    Colors.grey[700]!,
                  ),
                  SizedBox(width: 8.w),
                  _buildHeaderButton(
                    ref.tr('serve_import'),
                    AppColors.primary,
                    Colors.white,
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: state.isLoading && services.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  itemCount: services.length + 1,
                  itemBuilder: (context, index) {
                    if (index == services.length) {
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
                    return ServiceCard(service: services[index], ref: ref);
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
        textAlign: TextAlign.center,
        style: TextStyle(
          color: textColor,
          fontSize: 13.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
