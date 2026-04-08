import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Ganti dengan URL Vercel kamu
  static const String baseUrl = 'https://be-smart-dorm-mhse.vercel.app/api';

  // Get JWT Token dari local storage
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  // Save JWT Token
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt_token', token);
  }

  // Save User UID
  static Future<void> saveUserUID(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_uid', uid);
  }

  // Get User UID
  static Future<String?> getUserUID() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_uid');
  }

  // Clear All (Logout)
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
    await prefs.remove('user_uid');
  }

  // ============================
  // AUTHENTICATION
  // ============================

  static Future<Map<String, dynamic>?> register({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
          'name': name,
        }),
      );

      if (response.statusCode == 201) {
        final json = jsonDecode(response.body);
        await saveToken(json['token']);
        await saveUserUID(json['uid']);
        return json;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['error'] ?? 'Register failed');
      }
    } catch (e) {
      print('Register error: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>?> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        await saveToken(json['token']);
        await saveUserUID(json['uid']);
        return json;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['error'] ?? 'Login failed');
      }
    } catch (e) {
      print('Login error: $e');
      rethrow;
    }
  }

  // ============================
  // PROFILE
  // ============================

  static Future<Map<String, String>> _getHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<Map<String, dynamic>?> getProfile(String uid) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/profile/$uid'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return json['data'];
      }
      return null;
    } catch (e) {
      print('Get profile error: $e');
      return null;
    }
  }

  static Future<bool> updateProfile({
    required String uid,
    required String name,
    required Map<String, dynamic> profile,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('$baseUrl/profile/$uid'),
        headers: headers,
        body: jsonEncode({
          'name': name,
          'profile': profile,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Update profile error: $e');
      return false;
    }
  }

  // ============================
  // DATASETS
  // ============================

  static Future<List<Map<String, dynamic>>> getDatasets() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/datasets'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(json['data'] ?? []);
      }
      return [];
    } catch (e) {
      print('Get datasets error: $e');
      return [];
    }
  }

  static Future<bool> addDataset({
    required String uid,
    required String method,
    required String studentName,
    required String data,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/datasets'),
        headers: headers,
        body: jsonEncode({
          'uid': uid,
          'method': method,
          'student_name': studentName,
          'data': data,
        }),
      );

      return response.statusCode == 201;
    } catch (e) {
      print('Add dataset error: $e');
      return false;
    }
  }

  // ============================
  // DOOR STATUS
  // ============================

  static Future<Map<String, dynamic>?> getDoorStatus(String uid) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/door/$uid'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return json['data'];
      }
      return null;
    } catch (e) {
      print('Get door status error: $e');
      return null;
    }
  }

  static Future<bool> updateDoorStatus({
    required String uid,
    required String status,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('$baseUrl/door/$uid'),
        headers: headers,
        body: jsonEncode({'status': status}),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Update door status error: $e');
      return false;
    }
  }

// ============================
// DEVICE TRIGGER (BIOMETRIC)
// ============================

static Future<Map<String, dynamic>?> triggerBiometric() async {
  try {
    final headers = await _getHeaders();

    final response = await http.post(
      Uri.parse('$baseUrl/device/trigger'),
      headers: headers,
    );

    print("STATUS: ${response.statusCode}");
    print("BODY: ${response.body}");

    // 🔥 HANDLE HTML ERROR (INI YANG KENA LU TADI)
    if (response.body.startsWith('<!DOCTYPE')) {
      throw Exception("Backend return HTML (route/auth error)");
    }

    final json = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return json;
    } else {
      throw Exception(json['error'] ?? 'Trigger failed');
    }
  } catch (e) {
    print('Trigger biometric error: $e');
    return null;
  }
}
}
