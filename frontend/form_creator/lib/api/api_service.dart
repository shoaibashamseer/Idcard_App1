// lib/api/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:form_creator/models/auth_model.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart'; // For secure storage
import 'package:form_creator/models/class_model.dart';
import 'package:form_creator/models/school_model.dart';
import 'package:form_creator/models/division_model.dart';

class ApiService {
  static const String _baseUrl = 'http://127.0.0.1:8000/api/'; // Adjust as per your setup

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  // --- Token Management ---
  Future<void> saveTokens(AuthTokens tokens) async {
    await _secureStorage.write(key: 'accessToken', value: tokens.accessToken);
    await _secureStorage.write(key: 'refreshToken', value: tokens.refreshToken);
  }

  Future<AuthTokens?> getTokens() async {
    final String? accessToken = await _secureStorage.read(key: 'accessToken');
    final String? refreshToken = await _secureStorage.read(key: 'refreshToken');
    if (accessToken != null && refreshToken != null) {
      return AuthTokens(accessToken: accessToken, refreshToken: refreshToken);
    }
    return null;
  }

  Future<void> deleteTokens() async {
    await _secureStorage.delete(key: 'accessToken');
    await _secureStorage.delete(key: 'refreshToken');
  }

  Future<String?> getAccessToken() async {
    return await _secureStorage.read(key: 'accessToken');
  }

  // --- Staff Login ---
  Future<AuthTokens?> staffLogin(String username, String password) async {
    final url = Uri.parse('${_baseUrl}staff-login/');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'username': username, 'password': password}),
    );

    if (response.statusCode == 200) {
      final tokens = AuthTokens.fromJson(json.decode(response.body));
      await saveTokens(tokens);
      return tokens;
    } else {
      print('Staff Login Failed: ${response.statusCode} - ${response.body}');
      return null;
    }
  }

  // --- Generic Authenticated Request Helper Methods ---
  // These are the methods that were not being found
  Future<http.Response> get(String endpoint) async {
    final accessToken = await getAccessToken();
    if (accessToken == null) {
      throw Exception('Access token not found. Please log in.');
    }
    final url = Uri.parse('$_baseUrl$endpoint');
    return http.get(
      url,
      headers: {'Authorization': 'Bearer $accessToken'},
    );
  }

  Future<http.Response> post(String endpoint, Map<String, dynamic> data) async {
    final accessToken = await getAccessToken();
    if (accessToken == null) {
      throw Exception('Access token not found. Please log in.');
    }
    final url = Uri.parse('$_baseUrl$endpoint');
    return http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: json.encode(data),
    );
  }

  Future<http.Response> put(String endpoint, Map<String, dynamic> data) async {
    final accessToken = await getAccessToken();
    if (accessToken == null) {
      throw Exception('Access token not found. Please log in.');
    }
    final url = Uri.parse('$_baseUrl$endpoint');
    return http.put(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: json.encode(data),
    );
  }

  Future<http.Response> delete(String endpoint) async {
    final accessToken = await getAccessToken();
    if (accessToken == null) {
      throw Exception('Access token not found. Please log in.');
    }
    final url = Uri.parse('$_baseUrl$endpoint');
    return http.delete(
      url,
      headers: {'Authorization': 'Bearer $accessToken'},
    );
  }

  // --- School CRUD Operations ---

  Future<List<School>> getSchools() async {
    try {
      final response = await this.get('schools/'); // Corrected: use this.get
      if (response.statusCode == 200) {
        List<dynamic> body = json.decode(response.body);
        return body.map((dynamic item) => School.fromJson(item)).toList();
      } else {
        print('Failed to load schools: ${response.statusCode} - ${response.body}');
        throw Exception('Failed to load schools');
      }
    } catch (e) {
      print('Error getting schools: $e');
      throw Exception('Error getting schools: $e');
    }
  }

  Future<School> createSchool(School school) async {
    try {
      final response = await this.post('schools/', school.toJson()); // Corrected: use this.post
      if (response.statusCode == 201) {
        return School.fromJson(json.decode(response.body));
      } else {
        print('Failed to create school: ${response.statusCode} - ${response.body}');
        throw Exception('Failed to create school');
      }
    } catch (e) {
      print('Error creating school: $e');
      throw Exception('Error creating school: $e');
    }
  }

  Future<School> updateSchool(School school) async {
    try {
      final response = await this.put('schools/${school.id}/', school.toJson()); // Corrected: use this.put
      if (response.statusCode == 200) {
        return School.fromJson(json.decode(response.body));
      } else {
        print('Failed to update school: ${response.statusCode} - ${response.body}');
        throw Exception('Failed to update school');
      }
    } catch (e) {
      print('Error updating school: $e');
      throw Exception('Error updating school: $e');
    }
  }

  Future<void> deleteSchool(int id) async {
    try {
      final response = await this.delete('schools/$id/'); // Corrected: use this.delete
      if (response.statusCode != 204) {
        print('Failed to delete school: ${response.statusCode} - ${response.body}');
        throw Exception('Failed to delete school');
      }
    } catch (e) {
      print('Error deleting school: $e');
      throw Exception('Error deleting school: $e');
    }
  }

  // --- Class CRUD Operations ---

  Future<List<SchoolClass>> getClasses({int? schoolId}) async {
    try {
      String endpoint = 'classes/';
      if (schoolId != null) {
        endpoint += '?school=$schoolId';
      }
      final response = await this.get(endpoint); // Corrected: use this.get
      if (response.statusCode == 200) {
        List<dynamic> body = json.decode(response.body);
        return body.map((dynamic item) => SchoolClass.fromJson(item)).toList();
      } else {
        print('Failed to load classes: ${response.statusCode} - ${response.body}');
        throw Exception('Failed to load classes');
      }
    } catch (e) {
      print('Error getting classes: $e');
      throw Exception('Error getting classes: $e');
    }
  }

  Future<SchoolClass> createClass(SchoolClass schoolClass) async {
    try {
      final response = await this.post('classes/', schoolClass.toJson()); // Corrected: use this.post
      if (response.statusCode == 201) {
        return SchoolClass.fromJson(json.decode(response.body));
      } else {
        print('Failed to create class: ${response.statusCode} - ${response.body}');
        throw Exception('Failed to create class');
      }
    } catch (e) {
      print('Error creating class: $e');
      throw Exception('Error creating class: $e');
    }
  }

  Future<SchoolClass> updateClass(SchoolClass schoolClass) async {
    try {
      final response = await this.put('classes/${schoolClass.id}/', schoolClass.toJson()); // Corrected: use this.put
      if (response.statusCode == 200) {
        return SchoolClass.fromJson(json.decode(response.body));
      } else {
        print('Failed to update class: ${response.statusCode} - ${response.body}');
        throw Exception('Failed to update class');
      }
    } catch (e) {
      print('Error updating class: $e');
      throw Exception('Error updating class: $e');
    }
  }

  Future<void> deleteClass(int id) async {
    try {
      final response = await this.delete('classes/$id/'); // Corrected: use this.delete
      if (response.statusCode != 204) {
        print('Failed to delete class: ${response.statusCode} - ${response.body}');
        throw Exception('Failed to delete class');
      }
    } catch (e) {
      print('Error deleting class: $e');
      throw Exception('Error deleting class: $e');
    }
  }
   // --- Division CRUD Operations ---

  // Fetches divisions, optionally filtered by school ID or class ID
  Future<List<Division>> getDivisions({int? schoolId, int? classId}) async {
    try {
      String endpoint = 'divisions/';
      if (schoolId != null) {
        endpoint += '?school=$schoolId';
      }
      if (classId != null) {
        endpoint += '${schoolId != null ? '&' : '?'}class=$classId'; // Appends with & or ?
      }

      final response = await this.get(endpoint);
      if (response.statusCode == 200) {
        List<dynamic> body = json.decode(response.body);
        return body.map((dynamic item) => Division.fromJson(item)).toList();
      } else {
        print('Failed to load divisions: ${response.statusCode} - ${response.body}');
        throw Exception('Failed to load divisions');
      }
    } catch (e) {
      print('Error getting divisions: $e');
      throw Exception('Error getting divisions: $e');
    }
  }

  Future<Division> createDivision(Division division) async {
    try {
      final response = await this.post('divisions/', division.toJson());
      if (response.statusCode == 201) {
        return Division.fromJson(json.decode(response.body));
      } else {
        print('Failed to create division: ${response.statusCode} - ${response.body}');
        throw Exception('Failed to create division');
      }
    } catch (e) {
      print('Error creating division: $e');
      throw Exception('Error creating division: $e');
    }
  }

  Future<Division> updateDivision(Division division) async {
    try {
      final response = await this.put('divisions/${division.id}/', division.toJson());
      if (response.statusCode == 200) {
        return Division.fromJson(json.decode(response.body));
      } else {
        print('Failed to update division: ${response.statusCode} - ${response.body}');
        throw Exception('Failed to update division');
      }
    } catch (e) {
      print('Error updating division: $e');
      throw Exception('Error updating division: $e');
    }
  }

  Future<void> deleteDivision(int id) async {
    try {
      final response = await this.delete('divisions/$id/');
      if (response.statusCode != 204) {
        print('Failed to delete division: ${response.statusCode} - ${response.body}');
        throw Exception('Failed to delete division');
      }
    } catch (e) {
      print('Error deleting division: $e');
      throw Exception('Error deleting division: $e');
    }
  }
}