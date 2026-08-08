class AppConstants {
  // 10.0.2.2 is the special host IP for Android Emulators to connect to local host.
  // We can default to localhost for web/iOS and let the user customize it in Settings.
  static const String defaultBaseUrl = 'http://localhost:8000';
  static const String defaultAndroidBaseUrl = 'http://10.0.2.2:8000';
  
  static const List<String> commonSymptoms = [
    'Fever',
    'Cough',
    'Shortness of Breath',
    'Chest Pain',
    'Headache',
    'Dizziness',
    'Nausea / Vomiting',
    'Diarrhoea',
    'Abdominal Pain',
    'Fatigue / Weakness',
    'Sore Throat',
    'Body Aches',
    'Loss of Taste / Smell',
    'Skin Rash',
    'Chills',
    'Joint Pain'
  ];

  static const List<String> bloodGroups = [
    'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'
  ];
}
