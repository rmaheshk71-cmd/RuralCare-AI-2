import 'dart:convert';

class TriageRecordModel {
  final int id;
  final int patientId;
  final List<String> symptoms;
  final double temperature;
  final int heartRate;
  final String bloodPressure;
  final int oxygenLevel;
  final bool isPregnant;
  final String? currentMedicines;
  final String riskLevel;
  final String diseasePrediction;
  final double confidence;
  final String? firstAid;
  final String? recommendedTests;
  final bool referralRequired;
  final String? explanation;
  final DateTime createdAt;

  TriageRecordModel({
    required this.id,
    required this.patientId,
    required this.symptoms,
    required this.temperature,
    required this.heartRate,
    required this.bloodPressure,
    required this.oxygenLevel,
    required this.isPregnant,
    this.currentMedicines,
    required this.riskLevel,
    required this.diseasePrediction,
    required this.confidence,
    this.firstAid,
    this.recommendedTests,
    required this.referralRequired,
    this.explanation,
    required this.createdAt,
  });

  factory TriageRecordModel.fromJson(Map<String, dynamic> json) {
    List<String> parsedSymptoms = [];
    if (json['symptoms'] != null) {
      try {
        var decoded = jsonDecode(json['symptoms']);
        if (decoded is List) {
          parsedSymptoms = decoded.map((e) => e.toString()).toList();
        }
      } catch (e) {
        parsedSymptoms = [json['symptoms'].toString()];
      }
    }
    
    return TriageRecordModel(
      id: json['id'] ?? 0,
      patientId: json['patient_id'] ?? 0,
      symptoms: parsedSymptoms,
      temperature: json['temperature'] != null ? double.parse(json['temperature'].toString()) : 98.6,
      heartRate: json['heart_rate'] ?? 72,
      bloodPressure: json['blood_pressure'] ?? '120/80',
      oxygenLevel: json['oxygen_level'] ?? 98,
      isPregnant: json['is_pregnant'] ?? false,
      currentMedicines: json['current_medicines'],
      riskLevel: json['risk_level'] ?? 'LOW',
      diseasePrediction: json['disease_prediction'] ?? 'Undetermined',
      confidence: json['confidence'] != null ? double.parse(json['confidence'].toString()) : 0.70,
      firstAid: json['first_aid'],
      recommendedTests: json['recommended_tests'],
      referralRequired: json['referral_required'] ?? false,
      explanation: json['explanation'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : DateTime.now(),
    );
  }
}
