// lib/providers/auth_provider.dart
import 'package:flutter/material.dart';
import 'package:form_creator/api/api_service.dart';
import 'package:form_creator/models/auth_model.dart'; // Make sure to import

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _errorMessage;

  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Check initial login status
  Future<void> checkLoginStatus() async {
    _isLoading = true;
    notifyListeners();
    final tokens = await _apiService.getTokens();
    _isAuthenticated = tokens != null;
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> staffLogin(String username, String password) async {
    _isLoading = true;
    _errorMessage = null; // Clear previous error
    notifyListeners();

    try {
      final AuthTokens? tokens = await _apiService.staffLogin(username, password);
      if (tokens != null) {
        _isAuthenticated = true;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _isAuthenticated = false;
        _errorMessage = 'Invalid username or password.'; // Generic error for UI
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isAuthenticated = false;
      _errorMessage = 'An error occurred: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    await _apiService.deleteTokens();
    _isAuthenticated = false;
    _isLoading = false;
    notifyListeners();
  }
}