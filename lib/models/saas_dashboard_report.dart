class SaaSDashboardReport {
  final int totalCompanies;
  final double monthlyRecurringRevenue;
  final int companiesWithOverduePayments;

  SaaSDashboardReport({
    required this.totalCompanies,
    required this.monthlyRecurringRevenue,
    required this.companiesWithOverduePayments,
  });

  factory SaaSDashboardReport.fromJson(Map<String, dynamic> json) {
    return SaaSDashboardReport(
      totalCompanies: json['totalCompanies'] ?? 0,
      monthlyRecurringRevenue: (json['monthlyRecurringRevenue'] as num?)?.toDouble() ?? 0.0,
      companiesWithOverduePayments: json['companiesWithOverduePayments'] ?? 0,
    );
  }
}
