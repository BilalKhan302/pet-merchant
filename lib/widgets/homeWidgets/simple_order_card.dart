import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../models/orderModels/merchant_order_models.dart';
import '../../viewModels/languageProvider/language_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../constants/colors.dart';

class SimpleOrderCard extends ConsumerWidget {
  final MerchantOrder order;

  const SimpleOrderCard({super.key, required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildRow(ref.tr('order_no_label'), order.orderNo),
                  SizedBox(height: 4.h),
                  _buildRow(
                    '${ref.tr('home_service_type')}: ',
                    'Pet service',
                  ), // Placeholder
                  SizedBox(height: 4.h),
                  _buildRow(
                    '${ref.tr('home_client')}: ',
                    'Customer Name',
                  ), // Placeholder
                  SizedBox(height: 8.h),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: '${ref.tr('home_amount')}: ',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextSpan(
                          text: '¥${order.totalAmount.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: AppColors.merchantThemeColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _buildStatusBadge(ref),
                  SizedBox(height: 12.h),
                  _buildCheckDetailsButton(ref),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13.sp, color: Colors.grey[600]),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.sp,
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(WidgetRef ref) {
    Color color;
    String text;

    final status =
        OrderStatus.values[(order.orderStatus >= 0 &&
                order.orderStatus < OrderStatus.values.length)
            ? order.orderStatus
            : 0];

    switch (status) {
      case OrderStatus.pending:
        color = Colors.orange;
        text = ref.tr('status_pending');
        break;
      case OrderStatus.accepted:
        color = Colors.blue;
        text = ref.tr('status_accepted');
        break;
      case OrderStatus.inService:
        color = Colors.blue;
        text = ref.tr('status_in_progress');
        break;
      case OrderStatus.completed:
        color = Colors.green;
        text = ref.tr('status_completed');
        break;
      case OrderStatus.settled:
        color = Colors.purple;
        text = ref.tr('status_settled');
        break;
      case OrderStatus.cancelled:
        color = Colors.red;
        text = ref.tr('status_cancelled');
        break;
      default:
        color = Colors.grey;
        text = 'Unknown';
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildCheckDetailsButton(WidgetRef ref) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: AppColors.merchantThemeColor,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        ref.tr('home_btn_check'),
        style: TextStyle(
          color: Colors.white,
          fontSize: 11.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
