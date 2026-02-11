import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/colors.dart';

class FilterChipGroup<T> extends StatelessWidget {
  final List<FilterItem<T>> items;
  final T selectedValue;
  final Function(T) onSelected;

  const FilterChipGroup({
    super.key,
    required this.items,
    required this.selectedValue,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Row(
        children: items.map((item) {
          final isSelected = item.value == selectedValue;
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: ChoiceChip(
              label: Text(
                item.label,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.grey[600],
                  fontSize: 13.sp,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              selected: isSelected,
              onSelected: (_) => onSelected(item.value),
              selectedColor: AppColors.primary,
              backgroundColor: Colors.grey[100],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.r),
                side: BorderSide.none,
              ),
              showCheckmark: false,
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class FilterItem<T> {
  final String label;
  final T value;

  FilterItem({required this.label, required this.value});
}
