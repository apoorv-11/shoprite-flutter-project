class AnalyticsSummary {
  final double averageCartValue;
  final int totalOrders;
  final String mostPurchasedCategory;
  final DateTime? highestSpendingDay;
  final double highestSpendingAmount;

  final Map<DateTime, double> spendingByDay;

  const AnalyticsSummary({
    required this.averageCartValue,
    required this.totalOrders,
    required this.mostPurchasedCategory,
    required this.highestSpendingDay,
    required this.highestSpendingAmount,
    required this.spendingByDay,
  });
}