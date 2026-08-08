import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/custom_card.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../utils/theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _apiUrlController = TextEditingController();
  final _apiKeyController = TextEditingController();
  final _latController = TextEditingController();
  final _lonController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    _apiUrlController.text = settings.apiBaseUrl;
    _apiKeyController.text = settings.geminiApiKey;
    _latController.text = settings.simulatedLat.toString();
    _lonController.text = settings.simulatedLon.toString();
  }

  void _saveApiSettings() async {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    await settings.updateApiBaseUrl(_apiUrlController.text.trim());
    await settings.updateGeminiApiKey(_apiKeyController.text.trim());
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('API settings updated successfully!'),
          backgroundColor: AppTheme.secondaryGreen,
        ),
      );
    }
  }

  void _saveLocationSettings() async {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    final lat = double.tryParse(_latController.text.trim());
    final lon = double.tryParse(_lonController.text.trim());

    if (lat != null && lon != null) {
      await settings.updateLocation(lat, lon);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Simulated coordinates updated!'),
            backgroundColor: AppTheme.secondaryGreen,
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter valid numeric coordinate values'),
          backgroundColor: AppTheme.criticalRed,
        ),
      );
    }
  }

  void _resetLocation() async {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    await settings.resetLocation();
    setState(() {
      _latController.text = settings.simulatedLat.toString();
      _lonController.text = settings.simulatedLon.toString();
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Location reset to default Dandi Village center'),
        ),
      );
    }
  }

  @override
  void dispose() {
    _apiUrlController.dispose();
    _apiKeyController.dispose();
    _latController.dispose();
    _lonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = Provider.of<SettingsProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('System Settings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Theme settings
            Text(
              'Appearance',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            CustomCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: SwitchListTile(
                title: const Text('Dark Theme Mode'),
                subtitle: const Text('Reduces eye strain in low-light environments'),
                value: settings.darkMode,
                activeColor: theme.colorScheme.primary,
                onChanged: (val) {
                  settings.toggleDarkMode(val);
                },
              ),
            ),
            const SizedBox(height: 24),

            // Backend & API configuration
            Text(
              'Backend Connections',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            CustomCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CustomTextField(
                    controller: _apiUrlController,
                    label: 'FastAPI Backend URL',
                    prefixIcon: Icons.dns_outlined,
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _apiKeyController,
                    label: 'Gemini API Key (Override)',
                    prefixIcon: Icons.vpn_key_outlined,
                    isPassword: true,
                    placeholder: 'Enter API Key if backend key is missing',
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'If left blank, calls will fallback to the key set in the FastAPI backend environment variables or rules-based offline analysis.',
                    style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  CustomButton(
                    text: 'Save Connection Settings',
                    onPressed: _saveApiSettings,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Location simulation setup
            Text(
              'Geographic Simulation (GPS)',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            CustomCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _latController,
                          label: 'Latitude',
                          prefixIcon: Icons.location_on_outlined,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          controller: _lonController,
                          label: 'Longitude',
                          prefixIcon: Icons.location_on_outlined,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          text: 'Reset Coordinates',
                          isSecondary: true,
                          color: Colors.grey.shade600,
                          onPressed: _resetLocation,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomButton(
                          text: 'Apply GPS',
                          onPressed: _saveLocationSettings,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
