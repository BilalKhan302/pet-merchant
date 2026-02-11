import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/colors.dart';
import '../../viewModels/languageProvider/language_provider.dart';
import '../../viewModels/productProvider/merchant_product_providers.dart';
import '../../viewModels/serviceProvider/merchant_service_provider.dart';
import '../../widgets/orderWidgets/filter_chip_group.dart';
import '../../widgets/orderWidgets/pagination_bar.dart';
import '../../widgets/productWidgets/product_card.dart';
import 'product_edit_screen.dart';

class ProductManagementTab extends ConsumerStatefulWidget {
  const ProductManagementTab({super.key});

  @override
  ConsumerState<ProductManagementTab> createState() =>
      _ProductManagementTabState();
}

class _ProductManagementTabState extends ConsumerState<ProductManagementTab> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(merchantProductProvider);
    final notifier = ref.read(merchantProductProvider.notifier);
    final serviceState = ref.watch(merchantServiceProvider);

    return Column(
      children: [
        _buildSearchAndFilters(context, ref, state, notifier, serviceState),
        Expanded(child: _buildProductList(context, ref, state, notifier)),
      ],
    );
  }

  Widget _buildSearchAndFilters(
    BuildContext context,
    WidgetRef ref,
    MerchantProductState state,
    MerchantProductNotifier notifier,
    MerchantServiceState serviceState,
  ) {
    return Container(
      padding: EdgeInsets.all(16.w),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search Bar
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: TextField(
              onChanged: (value) => notifier.setSearchQuery(value),
              decoration: InputDecoration(
                hintText: ref.tr('user_search_hint'),
                hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14.sp),
                border: InputBorder.none,
                icon: Icon(Icons.search, color: Colors.grey[400], size: 20.sp),
              ),
            ),
          ),
          SizedBox(height: 16.h),
          // Category Filter
          Row(
            children: [
              Text(
                ref.tr('product_category_label'),
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.grey[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: FilterChipGroup<String?>(
                  items: [
                    FilterItem(label: ref.tr('filter_all'), value: null),
                    ...serviceState.categories.map((c) {
                      return FilterItem(label: c.label, value: c.label);
                    }).toList(),
                  ],
                  selectedValue: state.selectedCategory,
                  onSelected: (val) => notifier.setCategory(val),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProductList(
    BuildContext context,
    WidgetRef ref,
    MerchantProductState state,
    MerchantProductNotifier notifier,
  ) {
    final products = state.paginatedProducts;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.all(16.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${ref.tr('store_tab_product')} (${state.filteredProducts.length})',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2D3436),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ProductEditScreen(),
                    ),
                  );
                },
                icon: Icon(Icons.add, size: 18.sp),
                label: Text(ref.tr('product_btn_add')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 8.h,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: state.isLoading && state.products.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : products.isEmpty
              ? Center(child: Text(ref.tr('no_results')))
              : ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  itemCount: products.length + 1,
                  itemBuilder: (context, index) {
                    if (index == products.length) {
                      return Padding(
                        padding: EdgeInsets.only(bottom: 20.h),
                        child: PaginationBar(
                          currentPage: state.currentPage,
                          totalPages: state.totalPages,
                          onPrevious: () => notifier.prevPage(),
                          onNext: () => notifier.nextPage(),
                          onPageSelected: (page) => notifier.setPage(page),
                          prevLabel: ref.tr('order_page_prev'),
                          nextLabel: ref.tr('order_page_next'),
                        ),
                      );
                    }
                    return ProductCard(product: products[index], ref: ref);
                  },
                ),
        ),
      ],
    );
  }
}
