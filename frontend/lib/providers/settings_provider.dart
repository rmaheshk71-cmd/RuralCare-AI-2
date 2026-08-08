import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';
import '../services/location_service.dart';

class SettingsProvider with ChangeNotifier {
  bool _darkMode = false;
  String _apiBaseUrl = AppConstants.defaultBaseUrl;
  String _geminiApiKey = '';
  double _simulatedLat = LocationService.defaultLatitude;
  double _simulatedLon = LocationService.defaultLongitude;

  bool get darkMode => _darkMode;
  String get apiBaseUrl => _apiBaseUrl;
  String get geminiApiKey => _geminiApiKey;
  double get simulatedLat => _simulatedLat;
  double get simulatedLon => _simulatedLon;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _darkMode = prefs.getBool('dark_mode') ?? false;
    _apiBaseUrl = prefs.getString('api_base_url') ?? AppConstants.defaultBaseUrl;
    _geminiApiKey = prefs.getString('gemini_api_key') ?? '';
    _simulatedLat = prefs.getDouble('simulated_lat') ?? LocationService.defaultLatitude;
    _simulatedLon = prefs.getDouble('simulated_lon') ?? LocationService.defaultLongitude;
    notifyListeners();
  }

  Future<void> toggleDarkMode(bool value) async {
    _darkMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', value);
    notifyListeners();
  }

  Future<void> updateApiBaseUrl(String value) async {
    _apiBaseUrl = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('api_base_url', value);
    notifyListeners();
  }

  Future<void> updateGeminiApiKey(String value) async {
    _geminiApiKey = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('gemini_api_key', value);
    notifyListeners();
  }

  Future<void> updateLocation(double lat, double lon) async {
    _simulatedLat = lat;
    _simulatedLon = lon;
    await LocationService.instance.updateSimulatedLocation(lat, lon);
    notifyListeners();
  }

  Future<void> resetLocation() async {
    _simulatedLat = LocationService.defaultLatitude;
    _simulatedLon = LocationService.defaultLongitude;
    await LocationService.instance.resetToDefault();
    notifyListeners();
  }
}
