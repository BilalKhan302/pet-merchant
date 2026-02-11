import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petmerchant/viewModels/languageProvider/language_provider.dart';
import '../../../viewModels/financialProvider/financial_management_provider.dart';
import '../../../widgets/financialWidgets/withdrawal_record_card.dart';

class WithdrawalManagementTab extends ConsumerWidget {
  const WithdrawalManagementTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(financialManagementProvider);

    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Container(
        padding: EdgeInsets.all(16.w),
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ref.tr('fin_withdraw_amount'),
              style: TextStyle(fontSize: 14.sp, color: Colors.grey[700]),
            ),
            SizedBox(height: 8.h),
            TextField(
              decoration: InputDecoration(
                hintText: ref.tr('fin_withdraw_hint'),
                hintStyle: TextStyle(fontSize: 14.sp, color: Colors.grey[400]),
                isDense: true,
                contentPadding: EdgeInsets.all(12.w),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(color: Colors.grey[200]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(color: Colors.grey[200]!),
                ),
              ),
            ),
            SizedBox(height: 24.h),
            _buildAccountInfo(context, ref),
            SizedBox(height: 24.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF3498DB)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    minimumSize: Size(80.w, 36.h),
                  ),
                  child: Text(
                    ref.tr('fin_btn_cancel'),
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: const Color(0xFF3498DB),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3498DB),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    minimumSize: Size(120.w, 36.h),
                  ),
                  child: Text(
                    ref.tr('fin_btn_confirm'),
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 32.h),
            Text(
              ref.tr('fin_records_title'),
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2D3436),
              ),
            ),
            SizedBox(height: 8.h),
            ...state.withdrawalRecords
                .map((record) => WithdrawalRecordCard(record: record))
                .toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountInfo(BuildContext context, WidgetRef ref) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ref.tr('fin_withdraw_account'),
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 12.h),
          _buildInfoRow(ref.tr('fin_account_type'), 'bank card'),
          SizedBox(height: 8.h),
          _buildInfoRow(ref.tr('fin_account_bank'), 'China Construction Bank'),
          SizedBox(height: 8.h),
          _buildInfoRow(ref.tr('fin_account_number'), '**** **** **** 1234'),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13.sp, color: Colors.grey[600]),
        ),
        Text(
          value,
          style: TextStyle(fontSize: 13.sp, color: const Color(0xFF2D3436)),
        ),
      ],
    );
  }
}
