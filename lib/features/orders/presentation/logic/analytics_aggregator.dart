import '../../domain/analytics_summary.dart';
import '../../domain/order.dart';

class AnalyticsAggregator {

  static AnalyticsSummary generate(List<Order> orders) {

    if (orders.isEmpty) {
      return const AnalyticsSummary(
        averageCartValue: 0,
        totalOrders: 0,
        mostPurchasedCategory: 'N/A',
        highestSpendingDay: null,
        highestSpendingAmount: 0,
        spendingByDay: {},
      );
    }

    double totalRevenue = 0;

    final Map<DateTime, double> spendingByDay = {};
    final Map<String, int> categoryFrequency = {};

    DateTime? highestDay;
    double highestAmount = 0;

    for (final order in orders) {

      totalRevenue += order.totalAmount;

      final day = DateTime(
        order.createdAt.year,
        order.createdAt.month,
        order.createdAt.day,
      );

      spendingByDay[day] =
          (spendingByDay[day] ?? 0) + order.totalAmount;

      if (spendingByDay[day]! > highestAmount) {
        highestAmount = spendingByDay[day]!;
        highestDay = day;
      }

      for (final item in order.items) {
        categoryFrequency[item.product.category] =
            (categoryFrequency[item.product.category] ?? 0) + item.quantity;
      }
    }

    final averageCartValue =
        totalRevenue / orders.length;

    String topCategory = 'N/A';
    int highestCount = 0;

    categoryFrequency.forEach((category, count) {
      if (count > highestCount) {
        highestCount = count;
        topCategory = category;
      }
    });

    return AnalyticsSummary(
      averageCartValue: averageCartValue,
      totalOrders: orders.length,
      mostPurchasedCategory: topCategory,
      highestSpendingDay: highestDay,
      highestSpendingAmount: highestAmount,
      spendingByDay: spendingByDay,
    );
  }
}