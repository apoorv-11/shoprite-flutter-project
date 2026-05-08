import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shoprite_flutter_app/features/orders/presentation/widgets/analytics_stat_card.dart';
import 'package:shoprite_flutter_app/features/orders/presentation/widgets/spending_line_chart.dart';

import '../state/analytics_provider.dart';

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    final analytics = ref.watch(analyticsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping Insights'),
      ),
      body: analytics.when(
        data: (data) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [

                SpendingLineChart(
                  spendingByDay: data.spendingByDay,
                ),

                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: AnalyticsStatCard(
                        title: 'Avg Cart',
                        value:
                        '₹${data.averageCartValue.toStringAsFixed(0)}',
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: AnalyticsStatCard(
                        title: 'Orders',
                        value: '${data.totalOrders}',
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                AnalyticsStatCard(
                  title: 'Most Purchased',
                  value: data.mostPurchasedCategory,
                ),

                const SizedBox(height: 16),

                AnalyticsStatCard(
                  title: 'Highest Spending Day',
                  value: data.highestSpendingDay != null
                      ? DateFormat('dd MMM yyyy')
                      .format(data.highestSpendingDay!)
                      : 'N/A',
                ),
              ],
            ),
          );
        },

        loading: () =>
        const Center(child: CircularProgressIndicator()),

        error: (e, _) =>
            Center(child: Text(e.toString())),
      ),
    );
  }
}