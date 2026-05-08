import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SpendingLineChart extends StatelessWidget {

  final Map<DateTime, double> spendingByDay;

  const SpendingLineChart({
    super.key,
    required this.spendingByDay,
  });

  @override
  Widget build(BuildContext context) {

    final sorted = spendingByDay.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    final totalSpent = sorted.fold<double>(0, (sum, entry) => sum + entry.value,);
    final rawMax = sorted
        .map((e) => e.value)
        .reduce((a, b) => a > b ? a : b);

    final roundedMax =
        ((rawMax / 2000).ceil()) * 2000;

    final interval = roundedMax / 5;

    final spots = <FlSpot>[];

    for (int i = 0; i < sorted.length; i++) {

      spots.add(
        FlSpot(
          i.toDouble(),
          sorted[i].value,
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Colors.white,
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Text(
            'SPENDING',
            style: Theme.of(context).textTheme.labelLarge,
          ),

          const SizedBox(height: 16),

          Text(
            '₹${totalSpent.toStringAsFixed(0)} spent overall',
            style: Theme.of(context)
                .textTheme
                .headlineSmall,
          ),

          const SizedBox(height: 4),

          Text(
            '${sorted.isNotEmpty ? DateFormat('dd MMM').format(sorted.first.key) : ''}'
                ' - '
                '${sorted.isNotEmpty ? DateFormat('dd MMM').format(sorted.last.key) : ''}',
            style: TextStyle(
              color: Colors.grey.shade600,
            ),
          ),

          const SizedBox(height: 28),

          SizedBox(
            height: 240,

            child: LineChart(

              LineChartData(

                minY: 0,
                maxY: roundedMax.toDouble(),

                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: interval,
                  getDrawingHorizontalLine: (_) {
                    return FlLine(
                      color: Colors.grey.shade200,
                      strokeWidth: 1,
                    );
                  },
                ),

                borderData: FlBorderData(
                  show: false,
                ),

                titlesData: FlTitlesData(

                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),

                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),

                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 42,

                      getTitlesWidget: (value, meta) {
                        return Text(
                          '₹${(value ~/ 1000)}K',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                          ),
                        );
                      },
                    ),
                  ),

                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1,

                      getTitlesWidget: (value, meta) {

                        final index = value.toInt();

                        if (index >= sorted.length) {
                          return const SizedBox();
                        }

                        return Padding(
                          padding: const EdgeInsets.only(top: 8),

                          child: Text(
                            DateFormat('dd')
                                .format(sorted[index].key),

                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                lineBarsData: [

                  LineChartBarData(

                    spots: spots,

                    isCurved: true,

                    curveSmoothness: 0.35,

                    color: const Color(0xFF17B26A),

                    barWidth: 4,

                    dotData: const FlDotData(
                      show: false,
                    ),

                    belowBarData: BarAreaData(
                      show: true,

                      color: const Color(0xFF17B26A)
                          .withOpacity(0.08),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}