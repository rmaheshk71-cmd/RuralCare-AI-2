class PatientModel {
  final int? id;
  final String name;
  final int age;
  final String gender;
  final String phone;
  final String village;
  final String? bloodGroup;
  final double? weight;
  final double? height;
  final String? medicalHistory;
  final String? allergies;
  final DateTime? createdAt;

  PatientModel({
    this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.phone,
    required this.village,
    this.bloodGroup,
    this.weight,
    this.height,
    this.medicalHistory,
    this.allergies,
    this.createdAt,
  });

  factory PatientModel.fromJson(Map<String, dynamic> json) {
    return PatientModel(
      id: json['id'],
      name: json['name'] ?? '',
      age: json['age'] ?? 0,
      gender: json['gender'] ?? '',
      phone: json['phone'] ?? '',
      village: json['village'] ?? '',
      bloodGroup: json['blood_group'],
      weight: json['weight'] != null ? double.parse(json['weight'].toString()) : null,
      height: json['height'] != null ? double.parse(json['height'].toString()) : null,
      medicalHistory: json['medical_history'],
      allergies: json['allergies'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'age': age,
      'gender': gender,
      'phone': phone,
      'village': village,
      'blood_group': bloodGroup,
      'weight': weight,
      'height': height,
      'medical_history': medicalHistory,
      'allergies': allergies,
    };
  }
}
