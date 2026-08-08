import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/hospital.dart';
import '../utils/theme.dart';

class HospitalMap extends StatefulWidget {
  final double userLat;
  final double userLon;
  final List<HospitalModel> hospitals;
  final HospitalModel? selectedHospital;

  const HospitalMap({
    Key? key,
    required this.userLat,
    required this.userLon,
    required this.hospitals,
    this.selectedHospital,
  }) : super(key: key);

  @override
  State<HospitalMap> createState() => _HospitalMapState();
}

class _HospitalMapState extends State<HospitalMap> {
  late MapController _mapController;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
  }

  @override
  void didUpdateWidget(covariant HospitalMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedHospital != null) {
      _mapController.move(
        LatLng(widget.selectedHospital!.latitude, widget.selectedHospital!.longitude),
        14.0,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userPos = LatLng(widget.userLat, widget.userLon);

    // Build markers
    List<Marker> markers = [
      // Patient/Worker Marker
      Marker(
        point: userPos,
        width: 60,
        height: 60,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
                ],
              ),
              child: const Icon(
                Icons.person_pin_circle,
                color: AppTheme.primaryBlue,
                size: 24,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'You',
                style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    ];

    // Hospital Markers
    for (var h in widget.hospitals) {
      final isSelected = widget.selectedHospital?.id == h.id;
      markers.add(
        Marker(
          point: LatLng(h.latitude, h.longitude),
          width: 70,
          height: 70,
          child: Column(
            children: [
              Icon(
                Icons.local_hospital,
                color: isSelected ? AppTheme.criticalRed : AppTheme.secondaryGreen,
                size: isSelected ? 36 : 28,
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected ? AppTheme.criticalRed : Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.grey.shade300, width: 0.5),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 2, offset: Offset(0, 1)),
                  ],
                ),
                child: Text(
                  h.name.split(' ')[0], // short name
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black87,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 250,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: userPos,
            initialZoom: 12.0,
            maxZoom: 18.0,
            minZoom: 8.0,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.ruralcare.ai',
            ),
            MarkerLayer(markers: markers),
          ],
        ),
      ),
    );
  }
}
