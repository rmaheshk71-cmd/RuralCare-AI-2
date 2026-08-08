import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/patient_provider.dart';
import '../providers/triage_provider.dart';
import '../models/patient.dart';
import '../models/triage_record.dart';
import '../widgets/custom_card.dart';
import '../widgets/custom_text_field.dart';
import '../utils/theme.dart';

class PatientHistoryScreen extends StatefulWidget {
  const PatientHistoryScreen({Key? key}) : super(key: key);

  @override
  State<PatientHistoryScreen> createState() => _PatientHistoryScreenState();
}

class _PatientHistoryScreenState extends State<PatientHistoryScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.didChangeDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PatientProvider>(context, listen: false).fetchPatients();
    });
  }

  void _onSearchChanged() {
    Provider.of<PatientProvider>(context, listen: false)
        .fetchPatients(query: _searchController.text.trim());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final patientProvider = Provider.of<PatientProvider>(context);
    final triageProvider = Provider.of<TriageProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient Health Records'),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: _searchController,
                    label: 'Search Patient',
                    placeholder: 'Type patient name or village...',
                    prefixIcon: Icons.search_outlined,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () {
                    _searchController.clear();
                    patientProvider.fetchPatients();
                  },
                ),
              ],
            ),
          ),
          
          // Connect search controller change to query
          ElevatedButton(
            onPressed: _onSearchChanged,
            child: const Text('Search'),
          ),
          const SizedBox(height: 8),

          Expanded(
            child: patientProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : patientProvider.patients.isEmpty
                    ? const Center(child: Text('No patients found.'))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        itemCount: patientProvider.patients.length,
                        itemBuilder: (ctx, index) {
                          final patient = patientProvider.patients[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  patient.gender == 'Female' ? Icons.woman : Icons.man,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              title: Text(patient.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text('${patient.age} yrs • ${patient.village} • ${patient.phone}'),
                              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                              onTap: () {
                                _showPatientDetailSheet(context, patient, triageProvider);
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  void _showPatientDetailSheet(BuildContext context, PatientModel patient, TriageProvider triageProvider) {
    triageProvider.fetchHistory(patient.id!);
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (_, controller) {
            return Consumer<TriageProvider>(
              builder: (ctx, provider, child) {
                final theme = Theme.of(context);
                final isDark = theme.brightness == Brightness.dark;

                return Container(
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.cardDark : Colors.white,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  child: Column(
                    children: [
                      // Pull handle bar
                      Container(
                        margin: const EdgeInsets.symmetric(vertical: 12),
                        width: 40,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      
                      // Patient Demographics Summary Header
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                              child: Text(
                                patient.bloodGroup ?? 'N/A',
                                style: TextStyle(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    patient.name,
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                    ),
                                  ),
                                  Text(
                                    '${patient.age} yrs • ${patient.gender} • ${patient.village}',
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(),

                      Expanded(
                        child: ListView(
                          controller: controller,
                          padding: const EdgeInsets.all(20),
                          children: [
                            // Baseline Medical parameters
                            Text('Clinical Baseline', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 12),
                            CustomCard(
                              padding: const EdgeInsets.all(16),
                              child: Table(
                                columnWidths: const {
                                  0: FlexColumnWidth(1.2),
                                  1: FlexColumnWidth(2.0),
                                },
                                children: [
                                  _buildTableRow('Height:', '${patient.height ?? "N/A"} cm'),
                                  _buildTableRow('Weight:', '${patient.weight ?? "N/A"} kg'),
                                  _buildTableRow('History:', patient.medicalHistory ?? 'None declared'),
                                  _buildTableRow('Allergies:', patient.allergies ?? 'None declared'),
                                  _buildTableRow('Contact:', patient.phone),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Diagnostics History list
                            Text('Diagnostic & Triage Runs', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 12),
                            
                            provider.isLoading
                                ? const Center(child: CircularProgressIndicator())
                                : provider.patientHistory.isEmpty
                                    ? const Center(child: Padding(
                                        padding: EdgeInsets.all(20.0),
                                        child: Text('No previous triage sessions recorded.'),
                                      ))
                                    : ListView.builder(
                                        shrinkWrap: true,
                                        physics: const NeverScrollableScrollPhysics(),
                                        itemCount: provider.patientHistory.length,
                                        itemBuilder: (ctx, idx) {
                                          final record = provider.patientHistory[idx];
                                          return _buildTriageRecordCard(context, record);
                                        },
                                      ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  TableRow _buildTableRow(String label, String value) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6.0),
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6.0),
          child: Text(value, style: const TextStyle(fontSize: 13)),
        ),
      ],
    );
  }

  Widget _buildTriageRecordCard(BuildContext context, TriageRecordModel record) {
    final theme = Theme.of(context);
    
    // Risk colors
    Color riskColor;
    switch (record.riskLevel) {
      case 'CRITICAL':
        riskColor = AppTheme.criticalRed;
        break;
      case 'HIGH':
        riskColor = AppTheme.warningOrange;
        break;
      case 'MEDIUM':
        riskColor = AppTheme.accentTeal;
        break;
      default:
        riskColor = AppTheme.secondaryGreen;
    }

    final formattedDate = DateFormat('dd MMM yyyy, hh:mm a').format(record.createdAt);

    return CustomCard(
      padding: const EdgeInsets.all(16),
      onTap: () {
        _showTriageDetailsDialog(context, record);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: riskColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  record.riskLevel,
                  style: TextStyle(color: riskColor, fontWeight: FontWeight.bold, fontSize: 11),
                ),
              ),
              Text(
                formattedDate,
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            record.diseasePrediction,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 6),
          Text(
            'Symptoms: ${record.symptoms.join(", ")}',
            style: const TextStyle(fontSize: 13, color: Colors.grey),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Temp: ${record.temperature}°F  •  SpO2: ${record.oxygenLevel}%  •  BP: ${record.bloodPressure}',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
              ),
              if (record.referralRequired)
                Row(
                  children: const [
                    Icon(Icons.warning_amber, color: AppTheme.warningOrange, size: 16),
                    SizedBox(width: 4),
                    Text('Referral', style: TextStyle(color: AppTheme.warningOrange, fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _showTriageDetailsDialog(BuildContext context, TriageRecordModel record) {
    showDialog(
      context: context,
      builder: (ctx) {
        final theme = Theme.of(context);
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              const Icon(Icons.assignment, color: AppTheme.primaryBlue),
              const SizedBox(width: 8),
              const Text('Diagnosis Details'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildPopupDetailRow('Predicted Disease', record.diseasePrediction, isBold: true),
                _buildPopupDetailRow('Risk Category', record.riskLevel, 
                    color: record.riskLevel == 'CRITICAL' ? AppTheme.criticalRed : (record.riskLevel == 'HIGH' ? AppTheme.warningOrange : AppTheme.secondaryGreen)),
                _buildPopupDetailRow('AI Confidence', '${(record.confidence * 100).toStringAsFixed(0)}%'),
                _buildPopupDetailRow('Symptoms Checked', record.symptoms.join(", ")),
                _buildPopupDetailRow('Vitals Measured', 'Temp: ${record.temperature}°F\nHR: ${record.heartRate} bpm\nBP: ${record.bloodPressure}\nSpO2: ${record.oxygenLevel}%'),
                _buildPopupDetailRow('Current Medications', record.currentMedicines ?? 'None declared'),
                _buildPopupDetailRow('First Aid Guidelines', record.firstAid ?? 'Standard rest'),
                _buildPopupDetailRow('Recommended Tests', record.recommendedTests ?? 'None'),
                _buildPopupDetailRow('Referral Mandate', record.referralRequired ? 'YES - Immediate transport recommended' : 'NO - Treat at local rural clinic', 
                    color: record.referralRequired ? AppTheme.criticalRed : AppTheme.secondaryGreen),
                _buildPopupDetailRow('AI Reasoning Detail', record.explanation ?? 'N/A'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPopupDetailRow(String label, String value, {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
