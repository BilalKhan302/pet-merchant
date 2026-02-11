import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/colors.dart';
import '../../models/productModels/merchant_product_models.dart';
import '../../viewModels/languageProvider/language_provider.dart';
import '../../viewModels/productProvider/merchant_product_providers.dart';
import '../../views/productManagement/product_edit_screen.dart';
import '../../views/productManagement/product_detail_screen.dart';

class ProductCard extends StatelessWidget {
  final MerchantProduct product;
  final WidgetRef ref;

  const ProductCard({super.key, required this.product, required this.ref});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailScreen(product: product),
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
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
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Image
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: Container(
                    width: 80.w,
                    height: 80.h,
                    color: Colors.grey[100],
                    child: product.imageUrl.isNotEmpty
                        ? Image.network(product.imageUrl, fit: BoxFit.cover)
                        : Icon(
                            Icons.image,
                            color: Colors.grey[300],
                            size: 30.sp,
                          ),
                  ),
                ),
                SizedBox(width: 16.w),
                // Name and Category
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2D3436),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 4.h),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                        child: Text(
                          product.category,
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        product.description,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.grey[600],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ref
                          .tr('product_price_unit')
                          .replaceFirst(
                            '{price}',
                            product.price.toStringAsFixed(2),
                          ),
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      ref
                          .tr('product_stock_unit')
                          .replaceFirst('{stock}', product.stock.toString()),
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
                _buildStatusBadge(ref),
              ],
            ),
            SizedBox(height: 16.h),
            Divider(height: 1, color: Colors.grey[100]),
            SizedBox(height: 16.h),
            Row(
              children: [
                _buildActionButton(
                  ref.tr('serve_btn_edit'),
                  AppColors.primary,
                  true,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            ProductEditScreen(product: product),
                      ),
                    );
                  },
                ),
                SizedBox(width: 12.w),
                _buildActionButton(
                  ref.tr('serve_btn_delete'),
                  Colors.red,
                  false,
                  onTap: () => _showDeleteDialog(context),
                ),
                SizedBox(width: 12.w),
                _buildActionButton(
                  ref.tr(
                    product.status == 1
                        ? 'product_status_removed'
                        : 'product_status_available',
                  ),
                  Colors.grey[600]!,
                  false,
                  onTap: () {
                    ref
                        .read(merchantProductProvider.notifier)
                        .updateStatus(product.id, product.status == 1 ? 0 : 1);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(WidgetRef ref) {
    bool isAvailable = product.status == 1;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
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
          fontSize: 11.sp,
          color: isAvailable ? Colors.green[700] : Colors.grey[600],
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildActionButton(
    String label,
    Color color,
    bool isSolid, {
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 36.h,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSolid ? color : Colors.white,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: isSolid ? Colors.transparent : Colors.grey[300]!,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSolid ? Colors.white : color,
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          ref.tr('product_delete_confirm'),
          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              ref.tr('common_cancel'),
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
          TextButton(
            onPressed: () {
              ref
                  .read(merchantProductProvider.notifier)
                  .deleteProduct(product.id);
              Navigator.pop(context);
            },
            child: Text(
              ref.tr('common_confirm'),
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
