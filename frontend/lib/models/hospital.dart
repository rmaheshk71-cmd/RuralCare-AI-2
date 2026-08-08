import 'dart:convert';

class HospitalModel {
  final int id;
  final String name;
  final double latitude;
  final double longitude;
  final String contactNumber;
  final List<String> facilities;
  final int totalBeds;
  final int availableBeds;
  final double? distance;
  final String? travelTime;

  HospitalModel({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.contactNumber,
    required this.facilities,
    required this.totalBeds,
    required this.availableBeds,
    this.distance,
    this.travelTime,
  });

  factory HospitalModel.fromJson(Map<String, dynamic> json) {
    List<String> parsedFacilities = [];
    if (json['facilities'] != null) {
      try {
        var decoded = jsonDecode(json['facilities']);
        if (decoded is List) {
          parsedFacilities = decoded.map((e) => e.toString()).toList();
        }
      } catch (e) {
        parsedFacilities = [json['facilities'].toString()];
      }
    }

    return HospitalModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      latitude: json['latitude'] != null ? double.parse(json['latitude'].toString()) : 0.0,
      longitude: json['longitude'] != null ? double.parse(json['longitude'].toString()) : 0.0,
      contactNumber: json['contact_number'] ?? '',
      facilities: parsedFacilities,
      totalBeds: json['total_beds'] ?? 0,
      availableBeds: json['available_beds'] ?? 0,
      distance: json['distance'] != null ? double.parse(json['distance'].toString()) : null,
      travelTime: json['travel_time'],
    );
  }
}
