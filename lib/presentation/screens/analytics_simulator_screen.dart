import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/shamba_background_wrapper.dart';

import '../widgets/audio_guide_button.dart';

class AnalyticsSimulatorScreen extends StatefulWidget {
  const AnalyticsSimulatorScreen({super.key});

  @override
  State<AnalyticsSimulatorScreen> createState() => _AnalyticsSimulatorScreenState();
}

class _AnalyticsSimulatorScreenState extends State<AnalyticsSimulatorScreen> {
  double _rainfallMm = 0;
  double _feedInputKg = 0;

  @override
  Widget build(BuildContext context) {
    int projectedGainPercent = ((_rainfallMm / 1500 * 50) + (_feedInputKg / 500 * 50)).round();

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.analytics_rounded, color: Color(0xFFFCAB28), size: 22),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Analytics & Simulator',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12.0),
            child: AudioGuideButton(
              textSwahili: 'Utabiri wa mavuno na uchambuzi wa shamba. Tumia slider kuona matokeo.',
              textEnglish: 'Yield prediction and seasonal analytics. Adjust sliders to simulate returns.',
              label: 'Sikia / Listen',
            ),
          ),
        ],
      ),
      body: ShambaBackgroundWrapper(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Subtitle
              const Text(
                'Yield Simulator',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 6, offset: Offset(0, 2))],
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Harness data to predict your harvest. Adjust seasonal variables to simulate potential returns.',
                style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 16),

              // Simulator Control & Result Bento Card
              GlassCard(
                padding: const EdgeInsets.all(16),
                color: Colors.white.withValues(alpha: 0.88),
                borderColor: Colors.white.withValues(alpha: 0.5),
                child: Column(
                  children: [
                    _buildSliderRow(
                      label: 'Expected Rainfall Level (mm)',
                      value: _rainfallMm,
                      min: 200,
                      max: 1500,
                      unit: 'mm',
                      minLabel: '200mm (Dry)',
                      maxLabel: '1500mm (Lush)',
                      onChanged: (val) {
                        setState(() => _rainfallMm = val);
                        HapticFeedback.selectionClick();
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildSliderRow(
                      label: 'Fertilizer / Feed Input (kg)',
                      value: _feedInputKg,
                      min: 0,
                      max: 500,
                      unit: 'kg',
                      minLabel: '0kg (Organic)',
                      maxLabel: '500kg (Intensive)',
                      onChanged: (val) {
                        setState(() => _feedInputKg = val);
                        HapticFeedback.selectionClick();
                      },
                    ),
                    const SizedBox(height: 20),

                    // Result Glass Card Dark
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppTheme.primary,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))],
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'PROJECTED YIELD OUTPUT',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFBCF0AE), letterSpacing: 1.1),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '+$projectedGainPercent%',
                            style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w900, color: Color(0xFFFFAE2B)),
                          ),
                          const Text('Projected Gain', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 14),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _buildOutputBadge(Icons.water_drop, '${projectedGainPercent == 0 ? 0 : (1000 + projectedGainPercent * 12).round()} L Milk'),
                              _buildOutputBadge(Icons.grain, '${projectedGainPercent == 0 ? 0 : (80 + projectedGainPercent * 1.1).round()} Bags Maize'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Historical Rolling Performance Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Rolling 12-Month Performance',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      shadows: [Shadow(color: Colors.black54, blurRadius: 6, offset: Offset(0, 2))],
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: AppTheme.primary.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
                        child: const Text('Milk', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: AppTheme.accent.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
                        child: const Text('Maize', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildBarChartCard(),
              const SizedBox(height: 20),

              // Seasonal Comparison Cards
              Row(
                children: [
                  Expanded(
                    child: _buildSeasonCard(
                      title: 'High Yield Peak',
                      season: 'May - August',
                      badge: '+12% vs LY',
                      desc: 'Avg rainfall 920mm leading to peak pasture density.',
                      icon: Icons.trending_up,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSeasonCard(
                      title: 'Dry Season Dip',
                      season: 'Dec - February',
                      badge: '-8% vs LY',
                      desc: 'Critical focus on irrigation and silage stocks.',
                      icon: Icons.trending_down,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Smart Suggestion Card
              GlassCard(
                padding: const EdgeInsets.all(16),
                color: AppTheme.primary.withValues(alpha: 0.9),
                borderColor: Colors.white.withValues(alpha: 0.4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.lightbulb_rounded, color: Color(0xFFFFAE2B), size: 24),
                        SizedBox(width: 8),
                        Text('Smart Suggestion', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Based on simulator inputs, increasing fertilizer by 15kg in the next 10 days could boost your maize yield by another 4% before heavy rains start.',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Feed Strategy applied to Farm Plan!')),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppTheme.primary,
                        minimumSize: const Size(double.infinity, 42),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('Apply Feed Strategy', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Export Button
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Exporting Seasonal Report in PDF / CSV format...')),
                  );
                },
                icon: const Icon(Icons.file_download, size: 24),
                label: Column(
                  children: const [
                    Text('Export Seasonal Report', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    Text('Available in PDF / CSV formats', style: TextStyle(fontSize: 11, fontWeight: FontWeight.normal)),
                  ],
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFCAB28),
                  foregroundColor: const Color(0xFF2A1800),
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
              const SizedBox(height: 12),
              const Center(
                child: Text(
                  'Data synced with regional agricultural authority database (March 2026)',
                  style: TextStyle(color: Colors.white60, fontSize: 11, fontStyle: FontStyle.italic),
                ),
              ),
              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSliderRow({
    required String label,
    required double value,
    required double min,
    required double max,
    required String unit,
    required String minLabel,
    required String maxLabel,
    required Function(double) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF171D17))),
            Text('${value.round()}$unit', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppTheme.primary)),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppTheme.primary,
            inactiveTrackColor: AppTheme.primary.withValues(alpha: 0.15),
            thumbColor: AppTheme.primary,
            overlayColor: AppTheme.primary.withValues(alpha: 0.2),
            trackHeight: 6.0,
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(minLabel, style: const TextStyle(fontSize: 10, color: Color(0xFF72796E))),
            Text(maxLabel, style: const TextStyle(fontSize: 10, color: Color(0xFF72796E))),
          ],
        ),
      ],
    );
  }

  Widget _buildOutputBadge(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildBarChartCard() {
    final List<double> heights = [0.4, 0.55, 0.75, 0.85, 0.6, 0.45, 0.3, 0.25, 0.35, 0.5, 0.7, 0.9];
    final List<String> months = ['JAN', 'MAR', 'MAY', 'JUL', 'SEP', 'NOV'];

    return GlassCard(
      padding: const EdgeInsets.all(16),
      color: Colors.white.withValues(alpha: 0.88),
      borderColor: Colors.white.withValues(alpha: 0.5),
      child: SizedBox(
        height: 180,
        child: Column(
          children: [
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(heights.length, (index) {
                  final h = heights[index];
                  final isPeak = h >= 0.7;
                  return Container(
                    width: 14,
                    height: 140 * h,
                    decoration: BoxDecoration(
                      color: isPeak ? AppTheme.primary : AppTheme.accent.withValues(alpha: 0.6),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: months.map((m) => Text(m, style: const TextStyle(fontSize: 10, color: Color(0xFF72796E), fontWeight: FontWeight.bold))).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeasonCard({
    required String title,
    required String season,
    required String badge,
    required String desc,
    required IconData icon,
    required Color color,
  }) {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      color: Colors.white.withValues(alpha: 0.88),
      borderColor: Colors.white.withValues(alpha: 0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 20),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(badge, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: color)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(title.toUpperCase(), style: const TextStyle(fontSize: 9, color: Color(0xFF72796E), fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(season, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color)),
          ),
          const SizedBox(height: 4),
          Text(desc, style: const TextStyle(fontSize: 10, color: Color(0xFF42493E))),
        ],
      ),
    );
  }
}
