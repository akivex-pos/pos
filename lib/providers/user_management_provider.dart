import 'package:flutter/material.dart';

import '../api_service.dart';
import '../models/user.dart';

class UserManagementProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<User> _users = [];
  bool _isLoading = false;
  String? _error;

  List<User> get users => _users;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchUsers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _users = await _apiService.getUsers();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addUser(
      String username,
      String email,
      String password,
      Role role,
      ) async {
    try {
      await _apiService.createUser(username, email, password, role);
      await fetchUsers();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> editUser(
      int id,
      String username,
      Role role,
      ) async {
    try {
      await _apiService.updateUser(id, username, role);
      await fetchUsers();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> toggleUserActive(User user, bool active) async {
    try {
      await _apiService.updateUserStatus(user.id, active);
      final index = _users.indexWhere((u) => u.id == user.id);
      if (index != -1) {
        _users[index] = _users[index].copyWith(active: active);
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}
