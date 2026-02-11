import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petmerchant/viewModels/languageProvider/language_provider.dart';
import '../../../viewModels/financialProvider/financial_management_provider.dart';
import '../../../widgets/financialWidgets/bill_item_card.dart';

class BillingManagementTab extends ConsumerWidget {
  const BillingManagementTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(financialManagementProvider);

    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF3498DB)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6.r),
                ),
                minimumSize: Size(80.w, 32.h),
              ),
              child: Text(
                ref.tr('fin_btn_export'),
                style: TextStyle(
                  fontSize: 12.sp,
                  color: const Color(0xFF3498DB),
                ),
              ),
            ),
          ),
          _buildFilterRow(context, ref),
          SizedBox(height: 16.h),
          Expanded(
            child: ListView.builder(
              itemCount: state.bills.length,
              itemBuilder: (context, index) {
                return BillItemCard(bill: state.bills[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterRow(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        Text(
          ref.tr('fin_time_range'),
          style: TextStyle(fontSize: 13.sp, color: Colors.grey[700]),
        ),
        SizedBox(width: 8.w),
        _buildDropdown('this month'),
        SizedBox(width: 16.w),
        Text(
          ref.tr('fin_bill_type'),
          style: TextStyle(fontSize: 13.sp, color: Colors.grey[700]),
        ),
        SizedBox(width: 8.w),
        _buildDropdown('all'),
      ],
    );
  }

  Widget _buildDropdown(String value) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(fontSize: 13.sp, color: const Color(0xFF2D3436)),
          ),
          SizedBox(width: 4.w),
          Icon(Icons.keyboard_arrow_down, size: 16.sp),
        ],
      ),
    );
  }
}
