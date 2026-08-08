import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class ApiService {
  static ApiService? _instance;
  ApiService._();

  static ApiService get instance {
    _instance ??= ApiService._();
    return _instance!;
  }

  Future<String> getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    // Default base URL fallback
    String defaultUrl = AppConstants.defaultBaseUrl;
    // On Android emulators, default to 10.0.2.2 for convenience
    // This is resolved dynamically inside mobile environments but can be customized.
    return prefs.getString('api_base_url') ?? defaultUrl;
  }

  Future<Map<String, String>> _getHeaders({bool authRequired = true}) async {
    final headers = {'Content-Type': 'application/json'};
    if (authRequired) {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  // GET Request
  Future<http.Response> get(String endpoint, {bool authRequired = true}) async {
    final baseUrl = await getBaseUrl();
    final url = Uri.parse('$baseUrl$endpoint');
    final headers = await _getHeaders(authRequired: authRequired);
    return await http.get(url, headers: headers);
  }

  // POST Request
  Future<http.Response> post(String endpoint, Map<String, dynamic> body, {bool authRequired = true}) async {
    final baseUrl = await getBaseUrl();
    final url = Uri.parse('$baseUrl$endpoint');
    final headers = await _getHeaders(authRequired: authRequired);
    return await http.post(url, headers: headers, body: jsonEncode(body));
  }

  // Auth Operations
  Future<Map<String, dynamic>> register(String username, String password, String role) async {
    final response = await post('/auth/register', {
      'username': username,
      'password': password,
      'role': role,
    }, authRequired: false);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      final err = jsonDecode(response.body);
      throw Exception(err['detail'] ?? 'Registration failed');
    }
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await post('/auth/login', {
      'username': username,
      'password': password,
    }, authRequired: false);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', data['access_token']);
      await prefs.setString('user_role', data['role']);
      await prefs.setString('username', username);
      return data;
    } else {
      final err = jsonDecode(response.body);
      throw Exception(err['detail'] ?? 'Login failed');
    }
  }

  Future<Map<String, dynamic>> getMe() async {
    final response = await get('/auth/me');
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch user context');
    }
  }

  // Patient Operations
  Future<Map<String, dynamic>> registerPatient(Map<String, dynamic> patientData) async {
    final response = await post('/patients/', patientData);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      final err = jsonDecode(response.body);
      throw Exception(err['detail'] ?? 'Failed to register patient');
    }
  }

  Future<List<dynamic>> searchPatients({String? query}) async {
    String endpoint = '/patients/';
    if (query != null && query.isNotEmpty) {
      endpoint += '?search=${Uri.encodeComponent(query)}';
    }
    final response = await get(endpoint);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch patients');
    }
  }

  // Triage Operations
  Future<Map<String, dynamic>> createTriageRecord(Map<String, dynamic> triageData) async {
    final prefs = await SharedPreferences.getInstance();
    final customApiKey = prefs.getString('gemini_api_key');
    if (customApiKey != null && customApiKey.isNotEmpty) {
      triageData['api_key_override'] = customApiKey;
    }

    final response = await post('/triage/', triageData);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      final err = jsonDecode(response.body);
      throw Exception(err['detail'] ?? 'Failed to analyze triage');
    }
  }

  Future<List<dynamic>> getTriageHistory(int patientId) async {
    final response = await get('/triage/patient/$patientId');
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch patient triage history');
    }
  }

  // Hospital Operations
  Future<List<dynamic>> getHospitals({double? lat, double? lon}) async {
    String endpoint = '/hospitals/';
    if (lat != null && lon != null) {
      endpoint += '?lat=$lat&lon=$lon';
    }
    final response = await get(endpoint);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch hospital list');
    }
  }

  // Statistics
  Future<Map<String, dynamic>> getStatistics() async {
    final response = await get('/triage/statistics');
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch statistics');
    }
  }
}
