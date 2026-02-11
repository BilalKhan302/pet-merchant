import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petmerchant/viewModels/languageProvider/language_provider.dart';
import '../../viewModels/financialProvider/financial_models.dart';

class BillItemCard extends ConsumerWidget {
  final BillItem bill;

  const BillItemCard({super.key, required this.bill});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey[100]!)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ref.tr(bill.titleKey),
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF2D3436),
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                bill.timestamp,
                style: TextStyle(fontSize: 12.sp, color: Colors.grey),
              ),
            ],
          ),
          Text(
            '${bill.isRevenue ? '+' : '-'}¥${bill.amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: bill.isRevenue
                  ? const Color(0xFF2ECC71)
                  : const Color(0xFFE17055),
            ),
          ),
        ],
      ),
    );
  }
}
