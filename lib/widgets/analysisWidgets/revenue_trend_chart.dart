import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../viewModels/languageProvider/language_provider.dart';
import '../../viewModels/analyticsProvider/merchant_analytics_provider.dart';
import 'package:intl/intl.dart';

class RevenueTrendChart extends ConsumerWidget {
  const RevenueTrendChart({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsState = ref.watch(merchantAnalyticsProvider);
    final trends = analyticsState.trends;

    // Map trends to spots
    List<FlSpot> spots = [];
    if (trends.isNotEmpty) {
      for (int i = 0; i < trends.length; i++) {
        spots.add(FlSpot(i.toDouble(), trends[i].income));
      }
    } else {
      // Fallback or empty state
      spots = [const FlSpot(0, 0)];
    }

    // Determine max values for scaling
    double maxIncome = 1000;
    for (var t in trends) {
      if (t.income > maxIncome) maxIncome = t.income;
    }
    maxIncome = (maxIncome / 1000).ceil() * 1000.0 + 1000;

    return Column(
      children: [
        SizedBox(
          height: 200.h,
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (value) {
                  return FlLine(
                    color: Colors.grey.withOpacity(0.1),
                    strokeWidth: 1,
                  );
                },
              ),
              titlesData: FlTitlesData(
                show: true,
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    interval: 1,
                    getTitlesWidget: (value, meta) {
                      const style = TextStyle(color: Colors.grey, fontSize: 10);
                      int index = value.toInt();
                      if (index < 0 || index >= trends.length)
                        return const SizedBox();

                      // Show date every 2 items to avoid overlap
                      if (index % 2 != 0 && index != trends.length - 1)
                        return const SizedBox();

                      String text = trends[index].period;
                      // Try to format if it's a date
                      try {
                        DateTime dt = DateTime.parse(text);
                        text = DateFormat('MM-dd').format(dt);
                      } catch (_) {}

                      return SideTitleWidget(
                        meta: meta,
                        space: 4,
                        child: Text(text, style: style),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: maxIncome / 5,
                    getTitlesWidget: (value, meta) {
                      const style = TextStyle(color: Colors.grey, fontSize: 10);
                      return SideTitleWidget(
                        meta: meta,
                        child: Text(value.toInt().toString(), style: style),
                      );
                    },
                    reservedSize: 35,
                  ),
                ),
              ),
              borderData: FlBorderData(show: false),
              minX: 0,
              maxX: (trends.length - 1).toDouble().clamp(0, double.infinity),
              minY: 0,
              maxY: maxIncome,
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  color: AppColors.primary,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: AppColors.primary.withOpacity(0.15),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
