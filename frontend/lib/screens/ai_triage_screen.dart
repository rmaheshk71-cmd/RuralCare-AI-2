import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/patient_provider.dart';
import '../providers/triage_provider.dart';
import '../models/patient.dart';
import '../models/triage_record.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_card.dart';
import '../utils/constants.dart';
import '../utils/theme.dart';
import 'referral_screen.dart';

class AITriageScreen extends StatefulWidget {
  const AITriageScreen({Key? key}) : super(key: key);

  @override
  State<AITriageScreen> createState() => _AITriageScreenState();
}

class _AITriageScreenState extends State<AITriageScreen> {
  final _formKey = GlobalKey<FormState>();

  PatientModel? _selectedPatient;
  final List<String> _selectedSymptoms = [];
  
  final _tempController = TextEditingController(text: '98.6');
  final _hrController = TextEditingController(text: '72');
  final _bpController = TextEditingController(text: '120/80');
  final _o2Controller = TextEditingController(text: '98');
  final _medsController = TextEditingController();
  
  bool _isPregnant = false;
  TriageRecordModel? _analysisResult;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PatientProvider>(context, listen: false).fetchPatients();
    });
  }

  void _runAIAnalysis() async {
    if (_selectedPatient == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a patient first'),
          backgroundColor: AppTheme.warningOrange,
        ),
      );
      return;
    }

    if (_selectedSymptoms.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one symptom'),
          backgroundColor: AppTheme.warningOrange,
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    final triageProvider = Provider.of<TriageProvider>(context, listen: false);

    final data = {
      'patient_id': _selectedPatient!.id,
      'symptoms': _selectedSymptoms,
      'temperature': double.parse(_tempController.text.trim()),
      'heart_rate': int.parse(_hrController.text.trim()),
      'blood_pressure': _bpController.text.trim(),
      'oxygen_level': int.parse(_o2Controller.text.trim()),
      'is_pregnant': _isPregnant,
      'current_medicines': _medsController.text.trim().isEmpty ? null : _medsController.text.trim(),
    };

    final result = await triageProvider.runTriage(data);

    if (result != null) {
      setState(() {
        _analysisResult = result;
      });
      _showResultDialog(result);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(triageProvider.errorMessage ?? 'Diagnosis run failed'),
            backgroundColor: AppTheme.criticalRed,
          ),
        );
      }
    }
  }

  void _showResultDialog(TriageRecordModel record) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        final theme = Theme.of(context);
        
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

        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Center(
            child: Column(
              children: [
                Icon(
                  record.referralRequired ? Icons.warning_amber : Icons.check_circle_outline,
                  color: riskColor,
                  size: 50,
                ),
                const SizedBox(height: 8),
                Text(
                  'Triage Assessment',
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Risk label
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: riskColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'RISK LEVEL: ${record.riskLevel}',
                      style: TextStyle(
                        color: riskColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                _buildResultItem('Possible Diagnosis', record.diseasePrediction, isBold: true),
                _buildResultItem('Confidence Rate', '${(record.confidence * 100).toStringAsFixed(0)}%'),
                _buildResultItem('First Aid Steps', record.firstAid ?? 'Standard clinic observation'),
                _buildResultItem('Recommended Tests', record.recommendedTests ?? 'None'),
                _buildResultItem('AI Case Justification', record.explanation ?? 'N/A'),

                const Divider(height: 24),
                
                // Medicine Disclaimer
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.amber.shade200),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.info_outline, color: Colors.amber, size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Disclaimer: AI predictions are for diagnostic assistance. Treatment decisions require doctor validation.',
                          style: TextStyle(fontSize: 10, color: Colors.black87),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actionsAlignment: MainAxisAlignment.spaceBetween,
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
              },
              child: const Text('Dismiss'),
            ),
            if (record.referralRequired)
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.criticalRed),
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ReferralScreen()),
                  );
                },
                child: const Text('Find Hospital'),
              ),
          ],
        );
      },
    );
  }

  Widget _buildResultItem(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _tempController.dispose();
    _hrController.dispose();
    _bpController.dispose();
    _o2Controller.dispose();
    _medsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final patientProvider = Provider.of<PatientProvider>(context);
    final triageProvider = Provider.of<TriageProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Diagnostics & Triage'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Patient Selector Card
              CustomCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select Patient Profile',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(height: 20),
                    DropdownButtonFormField<PatientModel>(
                      hint: const Text('Choose patient name...'),
                      value: _selectedPatient,
                      isExpanded: true,
                      items: patientProvider.patients.map((p) {
                        return DropdownMenuItem(
                          value: p,
                          child: Text('${p.name} (${p.village})'),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedPatient = val;
                          if (val?.gender == 'Female') {
                            _isPregnant = false; // reset
                          }
                        });
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Symptoms Multi-Select Chip Board
              CustomCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select Patient Symptoms',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(height: 20),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: AppConstants.commonSymptoms.map((symptom) {
                        final isSelected = _selectedSymptoms.contains(symptom);
                        return FilterChip(
                          label: Text(symptom),
                          selected: isSelected,
                          selectedColor: theme.colorScheme.primary.withOpacity(0.2),
                          checkmarkColor: theme.colorScheme.primary,
                          labelStyle: TextStyle(
                            color: isSelected 
                                ? theme.colorScheme.primary 
                                : (isDark ? Colors.white70 : Colors.black87),
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                          onSelected: (val) {
                            setState(() {
                              if (val) {
                                _selectedSymptoms.add(symptom);
                              } else {
                                _selectedSymptoms.remove(symptom);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Vitals Inputs Card
              CustomCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Vital Signs & Parameters',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: _tempController,
                            label: 'Temp (°F)',
                            prefixIcon: Icons.thermostat_outlined,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) return 'Required';
                              if (double.tryParse(val) == null) return 'Invalid';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomTextField(
                            controller: _hrController,
                            label: 'Heart Rate (bpm)',
                            prefixIcon: Icons.favorite_border_outlined,
                            keyboardType: TextInputType.number,
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) return 'Required';
                              if (int.tryParse(val) == null) return 'Invalid';
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: _bpController,
                            label: 'Blood Pressure',
                            prefixIcon: Icons.speed_outlined,
                            placeholder: '120/80',
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) return 'Required';
                              if (!val.contains('/')) return 'Format: 120/80';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomTextField(
                            controller: _o2Controller,
                            label: 'Oxygen (SPO2 %)',
                            prefixIcon: Icons.bubble_chart_outlined,
                            keyboardType: TextInputType.number,
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) return 'Required';
                              final num = int.tryParse(val);
                              if (num == null || num <= 0 || num > 100) return 'Invalid';
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    
                    if (_selectedPatient?.gender == 'Female') ...[
                      const SizedBox(height: 8),
                      SwitchListTile(
                        title: const Text('Patient is Pregnant'),
                        subtitle: const Text('AI will adjust risks for fetal parameters'),
                        value: _isPregnant,
                        activeColor: theme.colorScheme.primary,
                        onChanged: (val) {
                          setState(() {
                            _isPregnant = val;
                          });
                        },
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Meds and history override
              CustomCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Medications & Context',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(height: 20),
                    CustomTextField(
                      controller: _medsController,
                      label: 'Current Medications',
                      prefixIcon: Icons.medication_outlined,
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              CustomButton(
                text: 'Launch AI Triage Diagnostics',
                isLoading: triageProvider.isLoading,
                onPressed: _runAIAnalysis,
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
