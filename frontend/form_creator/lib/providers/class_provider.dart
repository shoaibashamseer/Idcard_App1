// lib/providers/class_provider.dart
import 'package:flutter/material.dart';
import 'package:form_creator/api/api_service.dart';
import 'package:form_creator/models/class_model.dart';

class ClassProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<SchoolClass> _classes = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<SchoolClass> get classes => _classes;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // MODIFIED CONSTRUCTOR: Fetch immediately when provider is created
  ClassProvider({int? schoolId}) {
    print('TRACE: ClassProvider constructor called with schoolId: $schoolId');
    if (schoolId != null) {
      _fetchClassesInternal(schoolId); // Call internal method to fetch
    } else {
      print('TRACE: ClassProvider initialized without a schoolId.');
    }
  }

  // Renamed to internal to be clear it's called from constructor
  Future<void> _fetchClassesInternal(int schoolId) async {
    print('TRACE: _fetchClassesInternal initiated for schoolId: $schoolId');
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _classes = await _apiService.getClasses(schoolId: schoolId);
      print('TRACE: _fetchClassesInternal successful. Loaded ${_classes.length} classes.');
    } catch (e) {
      _errorMessage = 'API Error: ${e.toString()}';
      _classes = [];
      print('TRACE: _fetchClassesInternal failed: $_errorMessage');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Exposed method for explicit refresh (e.g., via refresh button)
  Future<void> fetchClasses(int schoolId) async {
    if (!_isLoading) { // Prevent multiple simultaneous fetches
      await _fetchClassesInternal(schoolId);
    } else {
      print('TRACE: fetchClasses called but already loading.');
    }
  }


  // Constructor can optionally take a schoolId to fetch classes immediately
/*  ClassProvider({int? schoolId}) {
    if (schoolId != null) {
      fetchClasses(schoolId);
    }
  }

  Future<void> fetchClasses(int schoolId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _classes = await _apiService.getClasses(schoolId: schoolId);
    } catch (e) {
      _errorMessage = e.toString();
      _classes = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
*/
  Future<bool> addClass(SchoolClass schoolClass) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final newClass = await _apiService.createClass(schoolClass);
      _classes.add(newClass);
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

  Future<bool> updateClass(SchoolClass schoolClass) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final updatedClass = await _apiService.updateClass(schoolClass);
      final index = _classes.indexWhere((c) => c.id == updatedClass.id);
      if (index != -1) {
        _classes[index] = updatedClass;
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

  Future<bool> deleteClass(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _apiService.deleteClass(id);
      _classes.removeWhere((c) => c.id == id);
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