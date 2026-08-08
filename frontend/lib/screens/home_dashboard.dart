import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/triage_provider.dart';
import '../widgets/custom_card.dart';
import '../widgets/stats_card.dart';
import '../utils/theme.dart';
import 'patient_registration_screen.dart';
import 'ai_triage_screen.dart';
import 'patient_history_screen.dart';
import 'referral_screen.dart';
import 'emergency_screen.dart';
import 'doctor_dashboard.dart';
import 'settings_screen.dart';

class HomeDashboard extends StatefulWidget {
  const HomeDashboard({Key? key}) : super(key: key);

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TriageProvider>(context, listen: false).fetchDashboardStats();
    });
  }

  Future<void> _refreshStats() async {
    await Provider.of<TriageProvider>(context, listen: false).fetchDashboardStats();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final triageProvider = Provider.of<TriageProvider>(context);
    final currentUser = authProvider.currentUser;

    final riskCounts = triageProvider.riskDistribution;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.health_and_safety, color: AppTheme.primaryBlue, size: 28),
            const SizedBox(width: 8),
            Text(
              'RuralCare AI',
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            onPressed: () async {
              await authProvider.logout();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, '/login');
              }
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshStats,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Header
              CustomCard(
                color: AppTheme.primaryBlue,
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hello, ${currentUser?.username ?? "Health Worker"}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            currentUser?.role == 'doctor' 
                                ? 'Specialist Diagnostic Portal' 
                                : 'Rural Clinic Triage System',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.85),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        currentUser?.role == 'doctor' ? 'DOCTOR' : 'HEALTH WORKER',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Title Section
              Text(
                'Triage Insights',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              // Vitals Statistics Grid
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.6,
                children: [
                  StatsCard(
                    title: 'Total Patients',
                    value: triageProvider.totalPatients.toString(),
                    icon: Icons.people_outline,
                    color: AppTheme.primaryBlue,
                  ),
                  StatsCard(
                    title: 'Critical Risk',
                    value: riskCounts['CRITICAL']?.toString() ?? '0',
                    icon: Icons.gpp_maybe_outlined,
                    color: AppTheme.criticalRed,
                  ),
                  StatsCard(
                    title: 'Moderate Risk',
                    value: riskCounts['MEDIUM']?.toString() ?? '0',
                    icon: Icons.warning_amber_outlined,
                    color: AppTheme.warningOrange,
                  ),
                  StatsCard(
                    title: 'Low Risk',
                    value: riskCounts['LOW']?.toString() ?? '0',
                    icon: Icons.check_circle_outline,
                    color: AppTheme.secondaryGreen,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Quick Actions
              Text(
                'Quick Actions',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              // Actions List
              _buildQuickAction(
                context: context,
                title: 'Register New Patient',
                subtitle: 'Record basic vitals and demographic data',
                icon: Icons.person_add_outlined,
                color: AppTheme.primaryBlue,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PatientRegistrationScreen()),
                  );
                },
              ),
              const SizedBox(height: 12),
              _buildQuickAction(
                context: context,
                title: 'AI Triage & Risk Prediction',
                subtitle: 'Analyze symptoms and vital readings with Gemini',
                icon: Icons.psychology_outlined,
                color: AppTheme.accentTeal,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AITriageScreen()),
                  );
                },
              ),
              const SizedBox(height: 12),
              _buildQuickAction(
                context: context,
                title: 'Patient History & Diagnostics',
                subtitle: 'Lookup patient list and view previous triage reports',
                icon: Icons.history_outlined,
                color: AppTheme.secondaryGreen,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PatientHistoryScreen()),
                  );
                },
              ),
              const SizedBox(height: 12),
              _buildQuickAction(
                context: context,
                title: 'Smart Referrals',
                subtitle: 'Find and coordinate nearest hospital routing',
                icon: Icons.map_outlined,
                color: AppTheme.warningOrange,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ReferralScreen()),
                  );
                },
              ),
              
              if (currentUser?.role == 'doctor') ...[
                const SizedBox(height: 12),
                _buildQuickAction(
                  context: context,
                  title: 'Doctor Analytics Dashboard',
                  subtitle: 'Clinical statistics and referral charts',
                  icon: Icons.analytics_outlined,
                  color: Colors.purple,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const DoctorDashboard()),
                    );
                  },
                ),
              ],
              
              const SizedBox(height: 20),
              
              // Big Emergency Red Button
              CustomCard(
                color: AppTheme.criticalRed.withOpacity(0.08),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const EmergencyScreen()),
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.emergency_outlined, color: AppTheme.criticalRed, size: 28),
                    SizedBox(width: 12),
                    Text(
                      'EMERGENCY REFERRAL & OUTREACH',
                      style: TextStyle(
                        color: AppTheme.criticalRed,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickAction({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return CustomCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark ? Colors.white60 : Colors.black45,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: Colors.grey.shade400),
        ],
      ),
    );
  }
}
