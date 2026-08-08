import 'package:flutter/material.dart';
import '../models/triage_record.dart';
import '../models/hospital.dart';
import '../services/api_service.dart';
import '../services/location_service.dart';

class TriageProvider with ChangeNotifier {
  List<TriageRecordModel> _patientHistory = [];
  bool _isLoading = false;
  String? _errorMessage;
  
  // Dashboard statistics
  int _totalPatients = 0;
  Map<String, int> _riskDistribution = {'LOW': 0, 'MEDIUM': 0, 'HIGH': 0, 'CRITICAL': 0};
  int _totalReferrals = 0;
  int _highRiskPatients = 0;
  List<dynamic> _recentTriages = [];

  // Referral / hospitals
  List<HospitalModel> _nearbyHospitals = [];

  List<TriageRecordModel> get patientHistory => _patientHistory;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get totalPatients => _totalPatients;
  Map<String, int> get riskDistribution => _riskDistribution;
  int get totalReferrals => _totalReferrals;
  int get highRiskPatients => _highRiskPatients;
  List<dynamic> get recentTriages => _recentTriages;
  List<HospitalModel> get nearbyHospitals => _nearbyHospitals;

  Future<void> fetchHistory(int patientId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await ApiService.instance.getTriageHistory(patientId);
      _patientHistory = data.map((json) => TriageRecordModel.fromJson(json)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<TriageRecordModel?> runTriage(Map<String, dynamic> triageData) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.instance.createTriageRecord(triageData);
      final record = TriageRecordModel.fromJson(res);
      _patientHistory.insert(0, record);
      _isLoading = false;
      notifyListeners();
      return record;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<void> fetchDashboardStats() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final stats = await ApiService.instance.getStatistics();
      _totalPatients = stats['total_patients'] ?? 0;
      _totalReferrals = stats['total_referrals'] ?? 0;
      _highRiskPatients = stats['high_risk_patients'] ?? 0;
      
      final dist = stats['risk_distribution'] as Map<String, dynamic>;
      _riskDistribution = dist.map((k, v) => MapEntry(k, int.parse(v.toString())));
      
      _recentTriages = stats['recent_triages'] ?? [];
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchNearbyHospitals() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final coords = await LocationService.instance.getCurrentLocation();
      final data = await ApiService.instance.getHospitals(
        lat: coords['latitude'],
        lon: coords['longitude'],
      );
      _nearbyHospitals = data.map((json) => HospitalModel.fromJson(json)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }
}
