import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../models/orderModels/merchant_order_models.dart';
import '../../viewModels/orderProvider/merchant_order_providers.dart';
import '../../viewModels/languageProvider/language_provider.dart';
import '../../constants/colors.dart';

class OrderDetailScreen extends ConsumerStatefulWidget {
  final int orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  ConsumerState<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends ConsumerState<OrderDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(merchantOrderProvider.notifier).getOrderDetails(widget.orderId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(merchantOrderProvider);
    final order = state.selectedOrder;

    return Scaffold(
      backgroundColor: AppColors.backgroundScaffoldLight,
      appBar: AppBar(
        title: Text(
          ref.tr('order_detail_title'),
          style: TextStyle(
            color: Colors.white,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.mainBgGradient),
        ),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: state.isLoading && order == null
          ? const Center(child: CircularProgressIndicator())
          : order == null
          ? Center(child: Text(state.error ?? "Order not found"))
          : SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Column(
                children: [
                  _buildStatusHeader(order),
                  SizedBox(height: 16.h),
                  _buildSection(ref.tr('order_info_section'), [
                    _buildDetailRow(ref.tr('order_no_label'), order.orderNo),
                    _buildDetailRow(
                      ref.tr('order_placed_label'),
                      "${order.serviceDate} ${order.serviceTime}",
                    ),
                    _buildDetailRow(
                      ref.tr('order_source_label'),
                      order.sourceType,
                    ),
                  ]),
                  SizedBox(height: 16.h),
                  _buildSection(ref.tr('order_customer_section'), [
                    _buildDetailRow(ref.tr('home_client'), order.contactName),
                    _buildDetailRow(
                      ref.tr('order_phone_label'),
                      order.contactPhone,
                    ),
                    _buildDetailRow(ref.tr('order_pet_info'), order.petInfo),
                  ]),
                  SizedBox(height: 16.h),
                  _buildSection(ref.tr('order_service_section'), [
                    _buildDetailRow(
                      ref.tr('order_service_id'),
                      order.serviceId.toString(),
                    ),
                    _buildDetailRow(
                      ref.tr('order_package_id'),
                      order.servicePackageId.toString(),
                    ),
                    _buildDetailRow(
                      ref.tr('order_quantity'),
                      order.quantity.toString(),
                    ),
                  ]),
                  SizedBox(height: 16.h),
                  _buildSection(ref.tr('order_payment_section'), [
                    _buildDetailRow(
                      ref.tr('order_total_label'),
                      "¥${order.totalAmount.toStringAsFixed(2)}",
                    ),
                    _buildDetailRow(
                      ref.tr('order_paid_label'),
                      "¥${order.paidAmount.toStringAsFixed(2)}",
                    ),
                    _buildDetailRow(
                      ref.tr('order_payment_status'),
                      _getPaymentStatusText(order.paymentStatus),
                    ),
                  ]),
                  SizedBox(height: 16.h),
                  if (order.customerRemark.isNotEmpty ||
                      order.merchantRemark.isNotEmpty)
                    _buildSection(ref.tr('order_remark_section'), [
                      if (order.customerRemark.isNotEmpty)
                        _buildDetailRow(
                          ref.tr('order_cust_remark'),
                          order.customerRemark,
                        ),
                      if (order.merchantRemark.isNotEmpty)
                        _buildDetailRow(
                          ref.tr('order_merch_remark'),
                          order.merchantRemark,
                        ),
                    ]),
                  SizedBox(height: 32.h),
                  _buildActions(order),
                ],
              ),
            ),
    );
  }

  Widget _buildStatusHeader(MerchantOrder order) {
    Color color;
    IconData icon;
    String statusText;

    final status =
        OrderStatus.values[(order.orderStatus >= 0 &&
                order.orderStatus < OrderStatus.values.length)
            ? order.orderStatus
            : 0];

    switch (status) {
      case OrderStatus.pending:
        color = Colors.orange;
        icon = Icons.hourglass_empty;
        statusText = ref.tr('status_pending');
        break;
      case OrderStatus.accepted:
        color = AppColors.primary;
        icon = Icons.check_circle_outline;
        statusText = ref.tr('status_accepted');
        break;
      case OrderStatus.inService:
        color = Colors.blue;
        icon = Icons.directions_run;
        statusText = ref.tr('status_in_progress');
        break;
      case OrderStatus.completed:
        color = Colors.green;
        icon = Icons.done_all;
        statusText = ref.tr('status_completed');
        break;
      case OrderStatus.settled:
        color = Colors.purple;
        icon = Icons.account_balance_wallet;
        statusText = ref.tr('status_settled');
        break;
      case OrderStatus.cancelled:
        color = Colors.red;
        icon = Icons.cancel;
        statusText = ref.tr('status_cancelled');
        break;
      default:
        color = Colors.grey;
        icon = Icons.help_outline;
        statusText = 'Unknown';
    }

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 32.sp),
          SizedBox(width: 16.w),
          Text(
            statusText,
            style: TextStyle(
              color: color,
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          Divider(height: 24.h),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100.w,
            child: Text(
              label,
              style: TextStyle(fontSize: 14.sp, color: Colors.grey[600]),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14.sp,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getPaymentStatusText(int status) {
    switch (status) {
      case 0:
        return "Unpaid";
      case 1:
        return "Paid";
      case 2:
        return "Refunded";
      default:
        return "Unknown";
    }
  }

  Widget _buildActions(MerchantOrder order) {
    final status =
        OrderStatus.values[(order.orderStatus >= 0 &&
                order.orderStatus < OrderStatus.values.length)
            ? order.orderStatus
            : 0];

    List<Widget> buttons = [];

    switch (status) {
      case OrderStatus.pending:
        buttons = [
          _buildActionBtn(
            ref.tr('order_btn_confirm'),
            AppColors.primary,
            () => _handleStatusUpdate(1, "Accept"),
          ),
          SizedBox(height: 12.h),
          _buildActionBtn(
            ref.tr('order_btn_reject'),
            Colors.red,
            () => _handleStatusUpdate(5, "Reject"),
          ),
        ];
        break;
      case OrderStatus.accepted:
        buttons = [
          _buildActionBtn(
            ref.tr('order_btn_start_service'),
            AppColors.primary,
            () => _handleStatusUpdate(2, "Start Service"),
          ),
          SizedBox(height: 12.h),
          _buildActionBtn(
            ref.tr('order_btn_cancel'),
            Colors.grey,
            () => _handleStatusUpdate(5, "Cancel"),
          ),
        ];
        break;
      case OrderStatus.inService:
        buttons = [
          _buildActionBtn(
            ref.tr('status_completed_order'),
            AppColors.primary,
            () => _handleStatusUpdate(3, "Complete"),
          ),
        ];
        break;
      case OrderStatus.completed:
        buttons = [
          _buildActionBtn(
            ref.tr('order_btn_settle'),
            AppColors.primary,
            () => _handleStatusUpdate(4, "Settle"),
          ),
          SizedBox(height: 12.h),
          _buildActionBtn(
            ref.tr('order_btn_refund'),
            Colors.orange,
            () => _showRefundDialog(order),
          ),
        ];
        break;
      default:
        break;
    }

    return Column(children: buttons);
  }

  Widget _buildActionBtn(String label, Color color, VoidCallback onTap) {
    return SizedBox(
      width: double.infinity,
      height: 50.h,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          elevation: 0,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  void _handleStatusUpdate(int status, String actionLabel) {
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
                  .updateStatus(
                    widget.orderId,
                    status,
                    "Processed: $actionLabel",
                  );
              Navigator.pop(context);
            },
            child: Text(actionLabel),
          ),
        ],
      ),
    );
  }

  void _showRefundDialog(MerchantOrder order) {
    final amountController = TextEditingController(
      text: order.totalAmount.toString(),
    );
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(ref.tr('order_refund_title')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: amountController,
              decoration: InputDecoration(
                labelText: ref.tr('order_refund_amount'),
              ),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: reasonController,
              decoration: InputDecoration(
                labelText: ref.tr('order_refund_reason'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              final amount = double.tryParse(amountController.text) ?? 0.0;
              ref
                  .read(merchantOrderProvider.notifier)
                  .processRefund(
                    order.id,
                    "approve",
                    reasonController.text,
                    amount,
                  );
              Navigator.pop(context);
            },
            child: const Text("Refund"),
          ),
        ],
      ),
    );
  }
}
