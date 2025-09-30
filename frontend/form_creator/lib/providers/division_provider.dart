// lib/providers/division_provider.dart
import 'package:flutter/material.dart';
import 'package:form_creator/api/api_service.dart';
import 'package:form_creator/models/division_model.dart';

class DivisionProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Division> _divisions = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Division> get divisions => _divisions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  DivisionProvider({int? schoolId, int? classId}) {
    if (schoolId != null && classId != null) {
      fetchDivisions(schoolId: schoolId, classId: classId);
    }
  }

  Future<void> fetchDivisions({required int schoolId, required int classId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _divisions = await _apiService.getDivisions(schoolId: schoolId, classId: classId);
    } catch (e) {
      _errorMessage = e.toString();
      _divisions = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addDivision(Division division) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final newDivision = await _apiService.createDivision(division);
      _divisions.add(newDivision);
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

  Future<bool> updateDivision(Division division) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final updatedDivision = await _apiService.updateDivision(division);
      final index = _divisions.indexWhere((d) => d.id == updatedDivision.id);
      if (index != -1) {
        _divisions[index] = updatedDivision;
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

  Future<bool> deleteDivision(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _apiService.deleteDivision(id);
      _divisions.removeWhere((d) => d.id == id);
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