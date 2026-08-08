import 'package:shared_preferences/shared_preferences.dart';

class LocationService {
  static LocationService? _instance;
  LocationService._();

  static LocationService get instance {
    _instance ??= LocationService._();
    return _instance!;
  }

  // Dandi Village Center reference coordinates
  static const double defaultLatitude = 25.3444;
  static const double defaultLongitude = 81.8463;

  Future<Map<String, double>> getCurrentLocation() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Allow users to override location coordinates in settings to test sorting
    double lat = prefs.getDouble('simulated_lat') ?? defaultLatitude;
    double lon = prefs.getDouble('simulated_lon') ?? defaultLongitude;

    return {
      'latitude': lat,
      'longitude': lon,
    };
  }

  Future<void> updateSimulatedLocation(double latitude, double longitude) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('simulated_lat', latitude);
    await prefs.setDouble('simulated_lon', longitude);
  }

  Future<void> resetToDefault() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('simulated_lat');
    await prefs.remove('simulated_lon');
  }
}
