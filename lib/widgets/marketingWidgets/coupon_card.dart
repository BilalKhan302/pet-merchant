import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petmerchant/viewModels/languageProvider/language_provider.dart';
import '../../viewModels/marketingProvider/marketing_models.dart';

class CouponCard extends ConsumerWidget {
  final Coupon coupon;

  const CouponCard({super.key, required this.coupon});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isExpired = coupon.status == 'mkt_status_expired';

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey[100]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ref.tr(coupon.title),
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2D3436),
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  ref.tr(coupon.description),
                  style: TextStyle(fontSize: 13.sp, color: Colors.grey[600]),
                ),
                SizedBox(height: 12.h),
                Text(
                  '${ref.tr('mkt_received')}${coupon.receivedCount}/${coupon.totalCount}',
                  style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                ),
                SizedBox(height: 4.h),
                Text(
                  coupon.validDate,
                  style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                ),
                SizedBox(height: 16.h),
                Row(
                  children: [
                    if (!isExpired) ...[
                      _buildActionBtn(ref.tr('mkt_btn_edit'), () {}),
                      SizedBox(width: 8.w),
                      _buildActionBtn(
                        ref.tr('mkt_btn_pause'),
                        () {},
                        color: Colors.orange,
                      ),
                    ] else ...[
                      _buildActionBtn(ref.tr('mkt_btn_copy'), () {}),
                      SizedBox(width: 8.w),
                      _buildActionBtn(
                        ref.tr('mkt_btn_delete'),
                        () {},
                        color: Colors.red,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                coupon.value,
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold,
                  color: isExpired ? Colors.grey : const Color(0xFFE17055),
                ),
              ),
              SizedBox(height: 8.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: isExpired
                      ? Colors.grey[100]
                      : const Color(0xFF2ECC71).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4.r),
                ),
                child: Text(
                  ref.tr(coupon.status),
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: isExpired ? Colors.grey : const Color(0xFF2ECC71),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionBtn(
    String label,
    VoidCallback onTap, {
    Color color = const Color(0xFF3498DB),
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
        decoration: BoxDecoration(
          border: Border.all(color: color),
          borderRadius: BorderRadius.circular(6.r),
          color: Colors.white,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
