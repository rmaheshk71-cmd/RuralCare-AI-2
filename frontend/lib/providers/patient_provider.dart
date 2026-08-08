import 'package:flutter/material.dart';
import '../models/patient.dart';
import '../services/api_service.dart';

class PatientProvider with ChangeNotifier {
  List<PatientModel> _patients = [];
  bool _isLoading = false;
  String? _errorMessage;
  PatientModel? _selectedPatient;

  List<PatientModel> get patients => _patients;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  PatientModel? get selectedPatient => _selectedPatient;

  void selectPatient(PatientModel? patient) {
    _selectedPatient = patient;
    notifyListeners();
  }

  Future<void> fetchPatients({String? query}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await ApiService.instance.searchPatients(query: query);
      _patients = data.map((json) => PatientModel.fromJson(json)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> registerPatient(PatientModel patient) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.instance.registerPatient(patient.toJson());
      final newPatient = PatientModel.fromJson(res);
      _patients.insert(0, newPatient); // Add to beginning of list
      _selectedPatient = newPatient;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
