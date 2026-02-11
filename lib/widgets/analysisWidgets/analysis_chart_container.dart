import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../viewModels/languageProvider/language_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AnalysisChartContainer extends ConsumerWidget {
  final String titleKey;
  final Widget child;
  final String? filterValue;
  final List<String>? filterOptions;
  final Function(String?)? onFilterChanged;

  const AnalysisChartContainer({
    super.key,
    required this.titleKey,
    required this.child,
    this.filterValue,
    this.filterOptions,
    this.onFilterChanged,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                ref.tr(titleKey),
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF2D3436),
                ),
              ),
              if (filterOptions != null && filterValue != null)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.blue.withOpacity(0.3)),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  height: 32.h,
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: filterValue,
                      icon: const Icon(
                        Icons.keyboard_arrow_down,
                        color: Colors.blue,
                        size: 18,
                      ),
                      elevation: 16,
                      style: TextStyle(color: Colors.blue, fontSize: 13.sp),
                      onChanged: onFilterChanged,
                      items: filterOptions!.map<DropdownMenuItem<String>>((
                        String value,
                      ) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(ref.tr(value)),
                        );
                      }).toList(),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 20.h),
          child,
        ],
      ),
    );
  }
}
