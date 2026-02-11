import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/colors.dart';
import '../../models/productModels/merchant_product_models.dart';
import '../../viewModels/languageProvider/language_provider.dart';
import '../../viewModels/productProvider/merchant_product_providers.dart';
import 'product_edit_screen.dart';

class ProductDetailScreen extends ConsumerWidget {
  final MerchantProduct product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch for updates to this product in the state (e.g. status changes)
    final state = ref.watch(merchantProductProvider);
    final currentProduct = state.products.firstWhere(
      (p) => p.id == product.id,
      orElse: () => product,
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(context, ref, currentProduct),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPriceAndStatus(ref, currentProduct),
                  SizedBox(height: 24.h),
                  _buildSectionTitle(ref.tr('product_name_label')),
                  Text(
                    currentProduct.name,
                    style: TextStyle(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2D3436),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  _buildSectionTitle(ref.tr('service_category_label')),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      currentProduct.category,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(height: 24.h),
                  _buildSectionTitle(ref.tr('product_description_label')),
                  Text(
                    currentProduct.description,
                    style: TextStyle(
                      fontSize: 15.sp,
                      color: Colors.grey[700],
                      height: 1.6,
                    ),
                  ),
                  SizedBox(height: 32.h),
                  _buildStockInfo(ref, currentProduct),
                  SizedBox(height: 100.h), // Space for bottom actions if any
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(context, ref, currentProduct),
    );
  }

  Widget _buildSliverAppBar(
    BuildContext context,
    WidgetRef ref,
    MerchantProduct product,
  ) {
    return SliverAppBar(
      expandedHeight: 300.h,
      pinned: true,
      elevation: 0,
      backgroundColor: AppColors.primary,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.edit, color: Colors.white),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ProductEditScreen(product: product),
              ),
            );
          },
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: product.imageUrl.isNotEmpty
            ? Image.network(product.imageUrl, fit: BoxFit.cover)
            : Container(
                color: Colors.grey[100],
                child: Icon(Icons.image, size: 80.sp, color: Colors.grey[300]),
              ),
      ),
    );
  }

  Widget _buildPriceAndStatus(WidgetRef ref, MerchantProduct product) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          ref
              .tr('product_price_unit')
              .replaceFirst('{price}', product.price.toStringAsFixed(2)),
          style: TextStyle(
            fontSize: 28.sp,
            fontWeight: FontWeight.bold,
            color: Colors.red,
          ),
        ),
        _buildStatusBadge(ref, product),
      ],
    );
  }

  Widget _buildStatusBadge(WidgetRef ref, MerchantProduct product) {
    bool isAvailable = product.status == 1;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: isAvailable ? Colors.green[50] : Colors.grey[100],
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: isAvailable ? Colors.green[100]! : Colors.grey[200]!,
        ),
      ),
      child: Text(
        ref.tr(
          isAvailable ? 'product_status_available' : 'product_status_removed',
        ),
        style: TextStyle(
          fontSize: 12.sp,
          color: isAvailable ? Colors.green[700] : Colors.grey[600],
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14.sp,
          color: Colors.grey[500],
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildStockInfo(WidgetRef ref, MerchantProduct product) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.inventory_2_outlined,
            color: Colors.grey[600],
            size: 20.sp,
          ),
          SizedBox(width: 12.w),
          Text(
            ref
                .tr('product_stock_unit')
                .replaceFirst('{stock}', product.stock.toString()),
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF2D3436),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(
    BuildContext context,
    WidgetRef ref,
    MerchantProduct product,
  ) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => _showDeleteDialog(context, ref, product),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                padding: EdgeInsets.symmetric(vertical: 12.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Text(ref.tr('serve_btn_delete')),
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                ref
                    .read(merchantProductProvider.notifier)
                    .updateStatus(product.id, product.status == 1 ? 0 : 1);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: EdgeInsets.symmetric(vertical: 12.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Text(
                ref.tr(
                  product.status == 1
                      ? 'product_status_removed'
                      : 'product_status_available',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(
    BuildContext context,
    WidgetRef ref,
    MerchantProduct product,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(ref.tr('product_delete_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(ref.tr('common_cancel')),
          ),
          TextButton(
            onPressed: () {
              ref
                  .read(merchantProductProvider.notifier)
                  .deleteProduct(product.id);
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Back to list
            },
            child: Text(
              ref.tr('common_confirm'),
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
