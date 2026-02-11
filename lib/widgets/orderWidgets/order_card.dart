import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../models/orderModels/merchant_order_models.dart';
import '../../viewModels/orderProvider/merchant_order_providers.dart';
import '../../views/homeScreens/order_detail_screen.dart';
import '../../viewModels/languageProvider/language_provider.dart';
import '../../constants/colors.dart';

class OrderCard extends StatelessWidget {
  final MerchantOrder order;
  final WidgetRef ref;

  const OrderCard({super.key, required this.order, required this.ref});

  @override
  Widget build(BuildContext context) {
    return Container(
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${ref.tr('order_no_label')} ${order.orderNo}',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    '${ref.tr('order_placed_label')} ${order.serviceDate} ${order.serviceTime}',
                    style: TextStyle(fontSize: 12.sp, color: Colors.grey[500]),
                  ),
                ],
              ),
              _buildStatusBadge(context),
            ],
          ),
          Divider(height: 24.h, thickness: 1, color: Colors.grey[100]),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Service ID: ${order.serviceId}', // Placeholder until service name is available
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
              Text(
                'pkg: ${order.servicePackageId}', // Placeholder
                style: TextStyle(fontSize: 13.sp, color: Colors.grey[500]),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            '¥${order.totalAmount.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          Divider(height: 24.h, thickness: 1, color: Colors.grey[100]),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: ref.tr('order_total_label'),
                      style: TextStyle(
                        fontSize: 15.sp,
                        color: Colors.black87,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextSpan(
                      text: ' ¥${order.totalAmount.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 18.sp,
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Row(children: _buildActions(context)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context) {
    Color color;
    Color bgColor;
    String text;

    // Mapping API int status to OrderStatus enum or directly to labels
    final status =
        OrderStatus.values[(order.orderStatus >= 0 &&
                order.orderStatus < OrderStatus.values.length)
            ? order.orderStatus
            : 0];

    switch (status) {
      case OrderStatus.pending:
        color = Colors.orange;
        bgColor = Colors.orange[50]!;
        text = ref.tr('status_pending');
        break;
      case OrderStatus.accepted:
        color = AppColors.primary;
        bgColor = AppColors.primary.withOpacity(0.1);
        text = ref.tr('status_accepted');
        break;
      case OrderStatus.inService:
        color = Colors.blue;
        bgColor = Colors.blue[50]!;
        text = ref.tr('status_in_progress');
        break;
      case OrderStatus.completed:
        color = Colors.green;
        bgColor = Colors.green[50]!;
        text = ref.tr('status_completed');
        break;
      case OrderStatus.settled:
        color = Colors.purple;
        bgColor = Colors.purple[50]!;
        text = ref.tr('status_settled');
        break;
      case OrderStatus.cancelled:
        color = Colors.red;
        bgColor = Colors.red[50]!;
        text = ref.tr('status_cancelled');
        break;
      default:
        color = Colors.grey;
        bgColor = Colors.grey[100]!;
        text = 'Unknown';
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  List<Widget> _buildActions(BuildContext context) {
    final status =
        OrderStatus.values[(order.orderStatus >= 0 &&
                order.orderStatus < OrderStatus.values.length)
            ? order.orderStatus
            : 0];

    switch (status) {
      case OrderStatus.pending:
        return [
          GestureDetector(
            onTap: () => _handleAction(context, 1, "Accept"),
            child: _buildActionButton(ref.tr('order_btn_confirm'), true),
          ),
          SizedBox(width: 8.w),
          GestureDetector(
            onTap: () => _handleAction(context, 5, "Reject"),
            child: _buildActionButton(ref.tr('order_btn_reject'), false),
          ),
        ];
      case OrderStatus.accepted:
        return [
          GestureDetector(
            onTap: () => _handleAction(context, 2, "Start Service"),
            child: _buildActionButton(ref.tr('order_btn_start_service'), true),
          ),
          SizedBox(width: 8.w),
          GestureDetector(
            onTap: () => _handleAction(context, 5, "Cancel"),
            child: _buildActionButton(ref.tr('order_btn_cancel'), false),
          ),
        ];
      case OrderStatus.inService:
        return [
          GestureDetector(
            onTap: () => _handleAction(context, 3, "Complete"),
            child: _buildActionButton(ref.tr('status_completed_order'), true),
          ),
        ];
      case OrderStatus.completed:
        return [
          GestureDetector(
            onTap: () => _navigateDetail(context),
            child: _buildActionButton(ref.tr('order_btn_details'), false),
          ),
          SizedBox(width: 8.w),
          GestureDetector(
            onTap: () => _handleAction(context, 4, "Settle"),
            child: _buildActionButton(ref.tr('order_btn_settle'), true),
          ),
        ];
      case OrderStatus.settled:
      case OrderStatus.cancelled:
        return [
          GestureDetector(
            onTap: () => _navigateDetail(context),
            child: _buildActionButton(ref.tr('order_btn_details'), false),
          ),
        ];
      default:
        return [];
    }
  }

  void _handleAction(BuildContext context, int status, String actionLabel) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Confirm $actionLabel"),
        content: Text("Are you sure you want to $actionLabel this order?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              ref
                  .read(merchantOrderProvider.notifier)
                  .updateStatus(order.id, status, "Processed: $actionLabel");
              Navigator.pop(context);
            },
            child: Text(actionLabel),
          ),
        ],
      ),
    );
  }

  void _navigateDetail(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OrderDetailScreen(orderId: order.id),
      ),
    );
  }

  Widget _buildActionButton(String label, bool isPrimary) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: isPrimary ? AppColors.primary : Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: isPrimary ? Colors.transparent : Colors.grey[300]!,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isPrimary ? Colors.white : Colors.grey[600],
          fontSize: 13.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
