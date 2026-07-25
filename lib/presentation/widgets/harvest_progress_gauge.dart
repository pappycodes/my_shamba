import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import 'glass_card.dart';

class HarvestProgressGauge extends StatelessWidget {
  final double currentMilk;
  final double milkGoal;
  final double currentEggs;
  final double eggGoal;

  const HarvestProgressGauge({
    super.key,
    required this.currentMilk,
    this.milkGoal = 30.0,
    required this.currentEggs,
    this.eggGoal = 40.0,
  });

  @override
  Widget build(BuildContext context) {
    final double milkRatio = (currentMilk / milkGoal).clamp(0.0, 1.0);
    final double eggRatio = (currentEggs / eggGoal).clamp(0.0, 1.0);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Text('🎯 Daily Production Goal', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${((milkRatio + eggRatio) / 2 * 100).round()}% Done',
                  style: const TextStyle(color: AppTheme.primary, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildGaugeItem(
                  title: 'Milk Target',
                  value: '${currentMilk.toStringAsFixed(1)} L',
                  sub: 'Goal: ${milkGoal.toInt()} L',
                  progress: milkRatio,
                  color: Colors.blue.shade600,
                  icon: Icons.water_drop_rounded,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildGaugeItem(
                  title: 'Egg Target',
                  value: '${currentEggs.toInt()} Pcs',
                  sub: 'Goal: ${eggGoal.toInt()} Pcs',
                  progress: eggRatio,
                  color: Colors.amber.shade700,
                  icon: Icons.egg_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGaugeItem({
    required String title,
    required String value,
    required String sub,
    required double progress,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 46,
                height: 46,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 4.5,
                  backgroundColor: color.withValues(alpha: 0.15),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
              Icon(icon, color: color, size: 20),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: color)),
                Text(sub, style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
