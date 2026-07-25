import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/ledger_entry_entity.dart';
import '../bloc/ledger_bloc.dart';
import '../widgets/add_ledger_entry_dialog.dart';
import '../widgets/shamba_background_wrapper.dart';
import '../widgets/audio_guide_button.dart';
import '../widgets/glass_card.dart';
import 'analytics_simulator_screen.dart';

class LedgerScreen extends StatefulWidget {
  final String farmId;
  const LedgerScreen({super.key, required this.farmId});

  @override
  State<LedgerScreen> createState() => _LedgerScreenState();
}

class _LedgerScreenState extends State<LedgerScreen> {
  @override
  void initState() {
    super.initState();
    context.read<LedgerBloc>().add(LoadEntries(widget.farmId));
  }

  @override
  Widget build(BuildContext context) {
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
              Icon(Icons.account_balance_wallet_rounded, color: Color(0xFFFCAB28), size: 22),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Cash Ledger & Finance',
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
              textSwahili: 'Daftari la fedha. Hapa unaweza kuona mapato na matumizi ya shamba lako.',
              textEnglish: 'Financial ledger. View farm income and expenses.',
              label: 'Sikia / Listen',
            ),
          ),
        ],
      ),
      body: ShambaBackgroundWrapper(
        child: BlocConsumer<LedgerBloc, LedgerState>(
          listener: (context, state) {
            if (state is LedgerError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message), backgroundColor: Colors.red),
              );
            }
          },
          builder: (context, state) {
            if (state is LedgerLoading) return const Center(child: CircularProgressIndicator());

            List<LedgerEntryEntity> entries = [];
            if (state is LedgerLoaded) {
              entries = state.entries;
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildNetSummaryCard(entries),
                  const SizedBox(height: 16),
                  _buildMetricsGrid(entries),
                  const SizedBox(height: 20),

                  // Section Title
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Recent Transactions',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          shadows: [Shadow(color: Colors.black54, blurRadius: 6, offset: Offset(0, 2))],
                        ),
                      ),
                      TextButton(
                        onPressed: () {},
                        child: const Text('See All', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  if (entries.isEmpty) ...[
                    GlassCard(
                      padding: const EdgeInsets.all(24),
                      color: Colors.white.withValues(alpha: 0.88),
                      borderColor: Colors.white.withValues(alpha: 0.5),
                      child: Center(
                        child: Column(
                          children: const [
                            Icon(Icons.account_balance_wallet_outlined, size: 48, color: AppTheme.primary),
                            SizedBox(height: 12),
                            Text('No transactions logged yet', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF171D17))),
                            SizedBox(height: 4),
                            Text('Tap "Log Expense / Income" below to add your first transaction.', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: Color(0xFF42493E))),
                          ],
                        ),
                      ),
                    ),
                  ] else ...[
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: entries.length,
                      itemBuilder: (context, index) {
                        final entry = entries[index];
                        return _buildTransactionCard(entry);
                      },
                    ),
                  ],
                  const SizedBox(height: 80),
                ],
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'ledger_fab',
        backgroundColor: const Color(0xFFFCAB28),
        onPressed: () => _showAddEntryDialog(context),
        icon: const Icon(Icons.add, color: Color(0xFF2A1800), size: 26),
        label: const Text(
          'Log Expense / Income',
          style: TextStyle(color: Color(0xFF2A1800), fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildNetSummaryCard(List<LedgerEntryEntity> entries) {
    double income = entries.where((e) => e.category == 'Income').fold(0, (sum, e) => sum + e.amount);
    double expense = entries.where((e) => e.category == 'Expense').fold(0, (sum, e) => sum + e.amount);
    double net = income - expense;

    return GlassCard(
      padding: const EdgeInsets.all(20),
      color: Colors.white.withValues(alpha: 0.88),
      borderColor: Colors.white.withValues(alpha: 0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'TOTAL NET BALANCE',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF42493E), letterSpacing: 1.1),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.trending_up, color: AppTheme.primary, size: 14),
                    SizedBox(width: 4),
                    Text('72% Net Gain', style: TextStyle(color: AppTheme.primary, fontSize: 11, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '+KSh ${net.toStringAsFixed(0)}',
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: AppTheme.primary),
          ),
          const SizedBox(height: 16),

          // Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: income > 0 ? (income / (income + expense)) : 0.72,
              backgroundColor: Colors.red.shade100,
              color: AppTheme.primary,
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 12),

          // Income vs Expense row
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(width: 10, height: 10, decoration: const BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Text('Income: KSh ${income.toStringAsFixed(0)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF42493E))),
                  ],
                ),
                const SizedBox(width: 16),
                Row(
                  children: [
                    Container(width: 10, height: 10, decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Text('Expense: KSh ${expense.toStringAsFixed(0)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF42493E))),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsGrid(List<LedgerEntryEntity> entries) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.15,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildMetricGridCard(
          title: 'Milk & Crop Sales',
          amount: '+KSh 210,000',
          subtitle: '14% vs last mo.',
          icon: Icons.payments,
          color: AppTheme.primary,
          subIcon: Icons.arrow_upward,
        ),
        _buildMetricGridCard(
          title: 'Feed & Veterinary',
          amount: '-KSh 61,500',
          subtitle: '5% cost increase',
          icon: Icons.shopping_cart,
          color: Colors.red,
          subIcon: Icons.arrow_downward,
        ),
        _buildMetricGridCard(
          title: 'Pending Receivables',
          amount: 'KSh 15,000',
          subtitle: 'Due in 4 days',
          icon: Icons.pending_actions,
          color: AppTheme.accent,
          subIcon: Icons.schedule,
        ),
        _buildMetricGridCard(
          title: 'Market Price Index',
          amount: 'Stable',
          subtitle: 'View Analysis',
          icon: Icons.insights,
          color: Colors.blue.shade800,
          subIcon: Icons.trending_flat,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AnalyticsSimulatorScreen()),
            );
          },
        ),
      ],
    );
  }

  Widget _buildMetricGridCard({
    required String title,
    required String amount,
    required String subtitle,
    required IconData icon,
    required Color color,
    required IconData subIcon,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      color: Colors.white.withValues(alpha: 0.88),
      borderColor: Colors.white.withValues(alpha: 0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 10, color: Color(0xFF42493E), fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(amount, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: color)),
              ),
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              children: [
                Icon(subIcon, size: 12, color: color),
                const SizedBox(width: 4),
                Text(subtitle, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color)),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildSampleTransactions() {
    return Column(
      children: [
        _buildTransactionCardItem(
          title: 'Bulk Milk Sale',
          date: 'Date: Today • Invoice #882',
          amount: '+KSh 45,000',
          isIncome: true,
          statusTag: 'Received',
          icon: Icons.local_shipping,
        ),
        const SizedBox(height: 10),
        _buildTransactionCardItem(
          title: 'Dairy Meal Restock',
          date: 'Date: Yesterday • Cooperatives Ltd.',
          amount: '-KSh 12,000',
          isIncome: false,
          statusTag: 'Paid',
          icon: Icons.inventory,
        ),
        const SizedBox(height: 10),
        _buildTransactionCardItem(
          title: 'Veterinary Services',
          date: 'Date: Oct 12 • Routine Checkup',
          amount: '-KSh 4,500',
          isIncome: false,
          statusTag: 'Paid',
          icon: Icons.medical_services,
        ),
      ],
    );
  }

  Widget _buildTransactionCard(LedgerEntryEntity entry) {
    final isIncome = entry.category == 'Income';
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      color: Colors.white.withValues(alpha: 0.88),
      borderColor: Colors.white.withValues(alpha: 0.5),
      child: Row(
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: isIncome ? AppTheme.primary : Colors.red.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isIncome ? Icons.local_shipping : Icons.shopping_cart,
              color: isIncome ? Colors.white : Colors.red.shade900,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.description, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF171D17))),
                const SizedBox(height: 2),
                Text(
                  '${entry.date.toString().substring(0, 10)}${entry.associatedParty != null ? ' • ${entry.associatedParty}' : ''}',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF42493E)),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isIncome ? '+' : '-'}KSh ${entry.amount.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: isIncome ? AppTheme.primary : Colors.red,
                ),
              ),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isIncome ? AppTheme.primary.withValues(alpha: 0.15) : Colors.red.shade100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  isIncome ? 'Received' : 'Paid',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: isIncome ? AppTheme.primary : Colors.red.shade900,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionCardItem({
    required String title,
    required String date,
    required String amount,
    required bool isIncome,
    required String statusTag,
    required IconData icon,
  }) {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      color: Colors.white.withValues(alpha: 0.88),
      borderColor: Colors.white.withValues(alpha: 0.5),
      child: Row(
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: isIncome ? AppTheme.primary : Colors.red.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: isIncome ? Colors.white : Colors.red.shade900,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF171D17))),
                const SizedBox(height: 2),
                Text(date, style: const TextStyle(fontSize: 12, color: Color(0xFF42493E))),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amount,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: isIncome ? AppTheme.primary : Colors.red,
                ),
              ),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isIncome ? AppTheme.primary.withValues(alpha: 0.15) : Colors.red.shade100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  statusTag,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: isIncome ? AppTheme.primary : Colors.red.shade900,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAddEntryDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AddLedgerEntryDialog(farmId: widget.farmId),
    );
  }
}
