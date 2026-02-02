class SaaSDashboardMetrics {
  final int totalCompanies;
  final double monthlyRecurringRevenue;
  final int companiesWithOverduePayments;

  SaaSDashboardMetrics({
    required this.totalCompanies,
    required this.monthlyRecurringRevenue,
    required this.companiesWithOverduePayments,
  });

  factory SaaSDashboardMetrics.fromJson(Map<String, dynamic> json) {
    return SaaSDashboardMetrics(
      totalCompanies: json['totalCompanies'] ?? 0,
      monthlyRecurringRevenue: (json['monthlyRecurringRevenue'] as num?)?.toDouble() ?? 0.0,
      companiesWithOverduePayments: json['companiesWithOverduePayments'] ?? 0,
    );
  }
}
