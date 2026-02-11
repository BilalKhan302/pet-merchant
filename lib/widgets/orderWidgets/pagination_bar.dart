import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/colors.dart';

class PaginationBar extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final Function() onPrevious;
  final Function() onNext;
  final Function(int) onPageSelected;
  final String prevLabel;
  final String nextLabel;

  const PaginationBar({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.onPrevious,
    required this.onNext,
    required this.onPageSelected,
    required this.prevLabel,
    required this.nextLabel,
  });

  @override
  Widget build(BuildContext context) {
    if (totalPages <= 1) return const SizedBox.shrink();

    return Container(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildTextButton(prevLabel, currentPage > 1 ? onPrevious : null),
          SizedBox(width: 8.w),
          Row(
            children: () {
              const int windowSize = 4;
              const int step = windowSize - 1;
              final int startPage = ((currentPage - 1) ~/ step) * step + 1;
              final int endPage = (startPage + step) > totalPages
                  ? totalPages
                  : (startPage + step);

              return List.generate(endPage - startPage + 1, (index) {
                final page = startPage + index;
                final isSelected = page == currentPage;
                return GestureDetector(
                  onTap: () => onPageSelected(page),
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 4.w),
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      page.toString(),
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.grey[600],
                        fontSize: 14.sp,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              });
            }(),
          ),
          SizedBox(width: 8.w),
          _buildTextButton(nextLabel, currentPage < totalPages ? onNext : null),
        ],
      ),
    );
  }

  Widget _buildTextButton(String label, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[400]!),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: onTap != null ? Colors.black87 : Colors.grey[400],
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
