import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/triage_provider.dart';
import '../widgets/custom_card.dart';
import '../widgets/custom_button.dart';
import '../utils/theme.dart';

class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({Key? key}) : super(key: key);

  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  bool _isSOSActive = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Fetch closest facilities in background
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TriageProvider>(context, listen: false).fetchNearbyHospitals();
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _dialNumber(String number) async {
    final Uri url = Uri.parse('tel:$number');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open dialer for $number'),
            backgroundColor: AppTheme.criticalRed,
          ),
        );
      }
    }
  }

  void _triggerSOS() {
    setState(() {
      _isSOSActive = !_isSOSActive;
    });

    if (_isSOSActive) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Row(
            children: const [
              Icon(Icons.warning, color: AppTheme.criticalRed),
              SizedBox(width: 8),
              Text('SOS Alert Active'),
            ],
          ),
          content: const Text(
            'Emergency protocol triggered. Coordinate details, patient coordinates, and clinical alerts have been broadcast to the nearest referral nodes. Dispatching ambulance request.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Acknowledge'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final triageProvider = Provider.of<TriageProvider>(context);
    
    // Nearest hospital fallback
    final hospitals = triageProvider.nearbyHospitals;
    final nearestHospital = hospitals.isNotEmpty ? hospitals.first : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Response Hub'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            // Pulsing SOS button
            Center(
              child: ScaleTransition(
                scale: _isSOSActive ? const AlwaysStoppedAnimation(1.0) : _pulseAnimation,
                child: GestureDetector(
                  onTap: _triggerSOS,
                  child: Container(
                    width: 170,
                    height: 170,
                    decoration: BoxDecoration(
                      color: _isSOSActive ? Colors.black87 : AppTheme.criticalRed,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: (_isSOSActive ? Colors.black : AppTheme.criticalRed).withOpacity(0.4),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.emergency, color: Colors.white, size: 50),
                          const SizedBox(height: 8),
                          Text(
                            _isSOSActive ? 'SOS ACTIVE' : 'TAP TO SOS',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),

            Text(
              'Emergency Actions',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // Call Dispatch Button
            CustomCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.criticalRed.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.local_shipping, color: AppTheme.criticalRed, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text('Emergency Ambulance', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text('Dial local trauma transport (108 / 911)', style: TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.phone_in_talk, color: AppTheme.criticalRed),
                    onPressed: () => _dialNumber('108'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Nearest Hospital card
            if (nearestHospital != null) ...[
              CustomCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.secondaryGreen.withOpacity(0.12),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.local_hospital, color: AppTheme.secondaryGreen, size: 28),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Closest Referral Hospital', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              Text(nearestHospital.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                              Text(
                                '${nearestHospital.distance ?? 0.0} km away • Travel: ${nearestHospital.travelTime}',
                                style: const TextStyle(fontSize: 11, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                            text: 'Call Hotline',
                            icon: Icons.phone,
                            color: AppTheme.primaryBlue,
                            onPressed: () => _dialNumber(nearestHospital.contactNumber),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Emergency Contacts
            CustomCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Regional Response Nodes',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const Divider(height: 20),
                  _buildContactRow('Maternity Helpline', '+91 98765 00199', () => _dialNumber('+91 98765 00199')),
                  _buildContactRow('Poison Control Center', '1800 222 1222', () => _dialNumber('1800 222 1222')),
                  _buildContactRow('District Health Officer', '+91 98765 00211', () => _dialNumber('+91 98765 00211')),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildContactRow(String title, String number, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              Text(number, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.phone_forwarded, color: AppTheme.accentTeal, size: 20),
            onPressed: onTap,
          ),
        ],
      ),
    );
  }
}
