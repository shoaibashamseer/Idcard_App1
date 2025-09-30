// lib/providers/school_provider.dart
import 'package:flutter/material.dart';
import 'package:form_creator/api/api_service.dart';
import 'package:form_creator/models/school_model.dart';

class SchoolProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<School> _schools = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<School> get schools => _schools;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  SchoolProvider() {
    fetchSchools(); // Fetch schools when the provider is created
  }

  Future<void> fetchSchools() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _schools = await _apiService.getSchools();
    } catch (e) {
      _errorMessage = e.toString();
      _schools = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addSchool(School school) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final newSchool = await _apiService.createSchool(school);
      _schools.add(newSchool);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateSchool(School school) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final updatedSchool = await _apiService.updateSchool(school);
      final index = _schools.indexWhere((s) => s.id == updatedSchool.id);
      if (index != -1) {
        _schools[index] = updatedSchool;
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteSchool(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _apiService.deleteSchool(id);
      _schools.removeWhere((school) => school.id == id);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}