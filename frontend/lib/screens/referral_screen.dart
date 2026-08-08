import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/triage_provider.dart';
import '../providers/settings_provider.dart';
import '../models/hospital.dart';
import '../widgets/custom_card.dart';
import '../widgets/custom_button.dart';
import '../widgets/hospital_map.dart';
import '../utils/theme.dart';

class ReferralScreen extends StatefulWidget {
  const ReferralScreen({Key? key}) : super(key: key);

  @override
  State<ReferralScreen> createState() => _ReferralScreenState();
}

class _ReferralScreenState extends State<ReferralScreen> {
  HospitalModel? _focusedHospital;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TriageProvider>(context, listen: false).fetchNearbyHospitals();
    });
  }

  Future<void> _makeCall(String phoneNumber) async {
    final Uri url = Uri.parse('tel:$phoneNumber');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not initiate call to $phoneNumber'),
            backgroundColor: AppTheme.criticalRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final triageProvider = Provider.of<TriageProvider>(context);
    final settingsProvider = Provider.of<SettingsProvider>(context);

    final userLat = settingsProvider.simulatedLat;
    final userLon = settingsProvider.simulatedLon;
    final hospitals = triageProvider.nearbyHospitals;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Hospital Referral'),
      ),
      body: Column(
        children: [
          // Map Canvas Section
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: HospitalMap(
              userLat: userLat,
              userLon: userLon,
              hospitals: hospitals,
              selectedHospital: _focusedHospital,
            ),
          ),
          
          // Hospital list title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Nearest Suitable Facilities',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${hospitals.length} Found',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),

          // Proximity list
          Expanded(
            child: triageProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : hospitals.isEmpty
                    ? const Center(child: Text('No referral hospitals in range.'))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        itemCount: hospitals.length,
                        itemBuilder: (ctx, index) {
                          final h = hospitals[index];
                          final isFocused = _focusedHospital?.id == h.id;

                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isFocused ? AppTheme.primaryBlue : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: CustomCard(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              h.name,
                                              style: theme.textTheme.titleMedium?.copyWith(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Distance: ${h.distance ?? 0.0} km • Travel time: ${h.travelTime ?? "N/A"}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: isDark ? Colors.white60 : Colors.black54,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      // Beds indicator badge
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: h.availableBeds > 5 
                                              ? AppTheme.secondaryGreen.withOpacity(0.12)
                                              : AppTheme.warningOrange.withOpacity(0.12),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Column(
                                          children: [
                                            Text(
                                              '${h.availableBeds}/${h.totalBeds}',
                                              style: TextStyle(
                                                color: h.availableBeds > 5 ? AppTheme.secondaryGreen : AppTheme.warningOrange,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                              ),
                                            ),
                                            const Text(
                                              'Beds Avail',
                                              style: TextStyle(fontSize: 8, color: Colors.grey),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Divider(height: 20),
                                  
                                  // Facilities wrap
                                  Text(
                                    'Specialties & Equipment:',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: h.facilities.map((fac) {
                                      return Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: isDark ? Colors.white12 : Colors.grey.shade100,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          fac,
                                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                  const SizedBox(height: 16),
                                  
                                  // Buttons Row
                                  Row(
                                    children: [
                                      Expanded(
                                        child: CustomButton(
                                          text: 'Call Hospital',
                                          isSecondary: true,
                                          icon: Icons.phone,
                                          color: AppTheme.accentTeal,
                                          onPressed: () => _makeCall(h.contactNumber),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: CustomButton(
                                          text: isFocused ? 'Focused' : 'Navigate',
                                          icon: Icons.directions_car,
                                          onPressed: () {
                                            setState(() {
                                              _focusedHospital = h;
                                            });
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Text('Focused camera on ${h.name} coordinates'),
                                                duration: const Duration(seconds: 1),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
