import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../viewModels/languageProvider/language_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AnalysisSummaryCard extends ConsumerWidget {
  final String titleKey;
  final String value;
  final String trendValue;
  final bool isTrendUp;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;

  const AnalysisSummaryCard({
    super.key,
    required this.titleKey,
    required this.value,
    required this.trendValue,
    required this.isTrendUp,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ref.tr(titleKey),
                style: TextStyle(
                  fontSize: 15.sp,
                  color: Colors.grey[500],
                  fontWeight: FontWeight.w400,
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                value,
                style: TextStyle(
                  fontSize: 32.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF2D3436),
                ),
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Icon(
                    isTrendUp ? Icons.arrow_upward : Icons.arrow_downward,
                    size: 14.sp,
                    color: isTrendUp
                        ? const Color(0xFF2ECC71)
                        : const Color(0xFFE74C3C),
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    ref.tr(
                      'data_compared_yesterday',
                      args: {'value': trendValue},
                    ),
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: isTrendUp
                          ? const Color(0xFF2ECC71)
                          : const Color(0xFFE74C3C),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(icon, color: iconColor, size: 24.sp),
            ),
          ),
        ],
      ),
    );
  }
}
