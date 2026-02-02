import 'package:flutter/material.dart';
import '../api_service.dart';
import '../models/saas_dashboard_metrics.dart';
import '../models/tenant_company.dart';

class SaaSDashboardProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  bool _isLoading = true;
  String? _error;
  SaaSDashboardMetrics? _metrics;
  List<TenantCompany> _allCompanies = [];
  List<TenantCompany> _filteredCompanies = [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  SaaSDashboardMetrics? get metrics => _metrics;
  List<TenantCompany> get filteredCompanies => _filteredCompanies;

  SaaSDashboardProvider() {
    fetchData();
  }

  Future<void> fetchData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final metricsFuture = _apiService.getSaaSDashboardMetrics();
      final companiesFuture = _apiService.getTenantCompanies();

      final results = await Future.wait([metricsFuture, companiesFuture]);
      
      _metrics = results[0] as SaaSDashboardMetrics;
      _allCompanies = results[1] as List<TenantCompany>;
      _filteredCompanies = _allCompanies;

    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void filterCompanies(String query) {
    if (query.isEmpty) {
      _filteredCompanies = _allCompanies;
    } else {
      _filteredCompanies = _allCompanies
          .where((company) =>
              company.name.toLowerCase().contains(query.toLowerCase()) ||
              company.adminEmail.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    notifyListeners();
  }
}
