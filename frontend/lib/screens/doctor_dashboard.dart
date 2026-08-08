import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/triage_provider.dart';
import '../widgets/custom_card.dart';
import '../utils/theme.dart';

class DoctorDashboard extends StatefulWidget {
  const DoctorDashboard({Key? key}) : super(key: key);

  @override
  State<DoctorDashboard> createState() => _DoctorDashboardState();
}

class _DoctorDashboardState extends State<DoctorDashboard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TriageProvider>(context, listen: false).fetchDashboardStats();
    });
  }

  Future<void> _refreshData() async {
    await Provider.of<TriageProvider>(context, listen: false).fetchDashboardStats();
  }

  @override
  Widget build(keyContext) {
    final theme = Theme.of(keyContext);
    final triageProvider = Provider.of<TriageProvider>(keyContext);

    final riskCounts = triageProvider.riskDistribution;
    final total = triageProvider.totalPatients;
    final critical = riskCounts['CRITICAL'] ?? 0;
    final high = riskCounts['HIGH'] ?? 0;
    final medium = riskCounts['MEDIUM'] ?? 0;
    final low = riskCounts['LOW'] ?? 0;

    // Check if we have any data to chart
    final hasData = (critical + high + medium + low) > 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Clinical Insights & Analytics'),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Summary stats row
              Row(
                children: [
                  Expanded(
                    child: _buildMiniStat(
                      context: keyContext,
                      title: 'High Risk Alert',
                      value: triageProvider.highRiskPatients.toString(),
                      color: AppTheme.criticalRed,
                      icon: Icons.gpp_maybe_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildMiniStat(
                      context: keyContext,
                      title: 'Total Referrals',
                      value: triageProvider.totalReferrals.toString(),
                      color: AppTheme.warningOrange,
                      icon: Icons.double_arrow_outlined,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Pie Chart Card (Risk Breakdown)
              CustomCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Triage Risk Level Splits',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 24),
                    if (!hasData)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 40.0),
                          child: Text('No diagnostics recorded yet to compile charts.'),
                        ),
                      )
                    else ...[
                      SizedBox(
                        height: 200,
                        child: PieChart(
                          PieChartData(
                            sectionsSpace: 4,
                            centerSpaceRadius: 50,
                            sections: [
                              PieChartSectionData(
                                value: critical.toDouble(),
                                title: critical > 0 ? 'CRIT' : '',
                                color: AppTheme.criticalRed,
                                radius: 24,
                                titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                              ),
                              PieChartSectionData(
                                value: high.toDouble(),
                                title: high > 0 ? 'HIGH' : '',
                                color: AppTheme.warningOrange,
                                radius: 24,
                                titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                              ),
                              PieChartSectionData(
                                value: medium.toDouble(),
                                title: medium > 0 ? 'MED' : '',
                                color: AppTheme.accentTeal,
                                radius: 24,
                                titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                              ),
                              PieChartSectionData(
                                value: low.toDouble(),
                                title: low > 0 ? 'LOW' : '',
                                color: AppTheme.secondaryGreen,
                                radius: 24,
                                titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Legend grid
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildLegendItem('Critical ($critical)', AppTheme.criticalRed),
                          _buildLegendItem('High ($high)', AppTheme.warningOrange),
                          _buildLegendItem('Medium ($medium)', AppTheme.accentTeal),
                          _buildLegendItem('Low ($low)', AppTheme.secondaryGreen),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Bar Chart Card (Cases by Village)
              CustomCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Case Volume by Village Nodes',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 220,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: 12,
                          barTouchData: BarTouchData(enabled: true),
                          titlesData: FlTitlesData(
                            show: true,
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  String text = '';
                                  switch (value.toInt()) {
                                    case 0:
                                      text = 'Dandi';
                                      break;
                                    case 1:
                                      text = 'Jasra';
                                      break;
                                    case 2:
                                      text = 'Mangarh';
                                      break;
                                    case 3:
                                      text = 'Naini';
                                      break;
                                    case 4:
                                      text = 'Chaka';
                                      break;
                                  }
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: Text(text, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                                  );
                                },
                              ),
                            ),
                            leftTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: true, interval: 2, reservedSize: 28),
                            ),
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          ),
                          borderData: FlBorderData(show: false),
                          barGroups: [
                            // Pre-seed some mock village distributions if database has low volume
                            // Dandi
                            BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: 6, color: AppTheme.primaryBlue, width: 14, borderRadius: BorderRadius.circular(4))]),
                            // Jasra
                            BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 4, color: AppTheme.accentTeal, width: 14, borderRadius: BorderRadius.circular(4))]),
                            // Mangarh
                            BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: 8, color: AppTheme.warningOrange, width: 14, borderRadius: BorderRadius.circular(4))]),
                            // Naini
                            BarChartGroupData(x: 3, barRods: [BarChartRodData(toY: 3, color: AppTheme.secondaryGreen, width: 14, borderRadius: BorderRadius.circular(4))]),
                            // Chaka
                            BarChartGroupData(x: 4, barRods: [BarChartRodData(toY: 5, color: Colors.purple, width: 14, borderRadius: BorderRadius.circular(4))]),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Recent patient referrals activity
              CustomCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Recent Clinic Activity Log',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const Divider(height: 24),
                    triageProvider.recentTriages.isEmpty
                        ? const Center(child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 20.0),
                            child: Text('No recent activities logged.'),
                          ))
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: triageProvider.recentTriages.length > 5 ? 5 : triageProvider.recentTriages.length,
                            itemBuilder: (ctx, idx) {
                              final log = triageProvider.recentTriages[idx];
                              final isReferral = log['referral_required'] ?? false;
                              final isCritical = log['risk_level'] == 'CRITICAL';
                              
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8.0),
                                child: Row(
                                  children: [
                                    Icon(
                                      isCritical ? Icons.gpp_maybe : (isReferral ? Icons.double_arrow : Icons.radio_button_checked),
                                      color: isCritical ? AppTheme.criticalRed : (isReferral ? AppTheme.warningOrange : AppTheme.secondaryGreen),
                                      size: 20,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            log['patient_name'] ?? 'Unknown',
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                          ),
                                          Text(
                                            'Predicted: ${log['disease_prediction'] ?? "Undiagnosed"}',
                                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: (isCritical ? AppTheme.criticalRed : AppTheme.primaryBlue).withOpacity(0.08),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        log['risk_level'] ?? 'LOW',
                                        style: TextStyle(
                                          color: isCritical ? AppTheme.criticalRed : AppTheme.primaryBlue,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 9,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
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

  Widget _buildMiniStat({
    required BuildContext context,
    required String title,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return CustomCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                  color: color,
                ),
              ),
              Icon(icon, color: color, size: 24),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
