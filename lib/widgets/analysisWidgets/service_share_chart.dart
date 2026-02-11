import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../viewModels/languageProvider/language_provider.dart';
import '../../viewModels/analyticsProvider/merchant_analytics_provider.dart';

class ServiceShareChart extends ConsumerWidget {
  const ServiceShareChart({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsState = ref.watch(merchantAnalyticsProvider);
    final distribution = analyticsState.serviceDistribution;

    // Define colors for top categories
    final chartColors = [
      AppColors.primary,
      AppColors.secondary,
      const Color(0xFF87CEEB),
      Colors.orange,
      Colors.green,
    ];

    return Column(
      children: [
        SizedBox(
          height: 200.h,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: 100,
              barTouchData: BarTouchData(enabled: false),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      const style = TextStyle(color: Colors.grey, fontSize: 10);
                      int index = value.toInt();
                      if (index < 0 || index >= distribution.length) {
                        return const SizedBox();
                      }
                      String text = distribution[index].category;
                      return SideTitleWidget(
                        meta: meta,
                        space: 4,
                        child: Text(text, style: style),
                      );
                    },
                    reservedSize: 22,
                  ),
                ),
                leftTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              barGroups: List.generate(distribution.length, (index) {
                final d = distribution[index];
                return BarChartGroupData(
                  x: index,
                  barRods: [
                    BarChartRodData(
                      toY: d.percentage,
                      color: chartColors[index % chartColors.length],
                      width: 30.w,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(6.r),
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
        SizedBox(height: 20.h),
        Wrap(
          spacing: 12.w,
          runSpacing: 8.h,
          alignment: WrapAlignment.center,
          children: List.generate(distribution.length, (index) {
            final d = distribution[index];
            return _LegendItem(
              color: chartColors[index % chartColors.length],
              label: '${d.category} ${d.percentage.toStringAsFixed(0)}%',
            );
          }),
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8.w,
          height: 8.w,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: 4.w),
        Text(
          label,
          style: TextStyle(fontSize: 11.sp, color: Colors.grey[600]),
        ),
      ],
    );
  }
}
