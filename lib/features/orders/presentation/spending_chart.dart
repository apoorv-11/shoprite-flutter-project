import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../domain/order.dart';

class SpendingChart extends StatelessWidget {
  const SpendingChart({super.key, required this.orders});

  final List<Order> orders;

  @override
  Widget build(BuildContext context) {
    final totals = _groupByMonth(orders);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Spending pulse', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          Text(
            // Insight: highlights recent peaks so users can time their next purchase.
            'Your last six months of spending to spot high-activity peaks.',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 140,
            child: CustomPaint(
              painter: _BarChartPainter(totals),
              child: const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }

  List<_MonthlyTotal> _groupByMonth(List<Order> orders) {
    final now = DateTime.now();
    final buckets = <_MonthlyTotal>[];
    for (var i = 5; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 1);
      final total = orders
          .where((order) => order.createdAt.year == month.year && order.createdAt.month == month.month)
          .fold(0.0, (sum, order) => sum + order.totalAmount);
      buckets.add(_MonthlyTotal(month: month, total: total));
    }
    return buckets;
  }
}

class _MonthlyTotal {
  _MonthlyTotal({required this.month, required this.total});

  final DateTime month;
  final double total;
}

class _BarChartPainter extends CustomPainter {
  _BarChartPainter(this.totals);

  final List<_MonthlyTotal> totals;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.primary;
    final maxTotal = totals.map((e) => e.total).fold<double>(0, (a, b) => a > b ? a : b);
    final barWidth = size.width / totals.length * 0.6;
    final gap = size.width / totals.length * 0.4;
    for (var i = 0; i < totals.length; i++) {
      final heightFactor = maxTotal == 0 ? 0 : (totals[i].total / maxTotal);
      final barHeight = (size.height - 24) * heightFactor;
      final left = i * (barWidth + gap) + gap / 2;
      final rect = Rect.fromLTWH(left, size.height - barHeight, barWidth, barHeight);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(8)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

