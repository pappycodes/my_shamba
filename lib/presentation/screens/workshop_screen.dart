import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/supply_bloc.dart';
import '../bloc/supply_state.dart';
import '../bloc/supply_event.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/supply_entity.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';
import 'auth_screen.dart';
import '../widgets/add_supply_dialog.dart';
import '../widgets/glass_card.dart';
import '../widgets/shamba_background_wrapper.dart';
import '../widgets/audio_guide_button.dart';

class WorkshopScreen extends StatefulWidget {
  final String farmId;
  const WorkshopScreen({super.key, required this.farmId});

  @override
  State<WorkshopScreen> createState() => _WorkshopScreenState();
}

class _WorkshopScreenState extends State<WorkshopScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    context.read<SupplyBloc>().add(LoadSupplies(widget.farmId));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
        title: Row(
          children: const [
            Icon(Icons.build_rounded, color: Color(0xFFFCAB28), size: 28),
            SizedBox(width: 8),
            Text('Workshop & Inputs', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12.0),
            child: AudioGuideButton(
              textSwahili: 'Zana na vifaa vya shamba. Hapa unaweza kuona pembejeo na zana za kazi.',
              textEnglish: 'Workshop and tools store. Track inventory and equipment.',
              label: 'Sikia / Listen',
            ),
          ),
        ],
      ),
      body: ShambaBackgroundWrapper(
        child: BlocListener<SupplyBloc, SupplyState>(
          listener: (context, state) {
            if (state is SupplyError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message), backgroundColor: Colors.red),
              );
            }
          },
          child: BlocBuilder<SupplyBloc, SupplyState>(
            builder: (context, state) {
              if (state is SupplyLoading) return const Center(child: CircularProgressIndicator());

              if (state is SupplyLoaded) {
                final durables = state.supplies.where((s) => s.category.toLowerCase() == 'tool' || s.category.toLowerCase() == 'durable').toList();
                final consumables = state.supplies.where((s) => s.category.toLowerCase() == 'consumable' || s.category.toLowerCase() == 'input').toList();

                return Column(
                  children: [
                    const SizedBox(height: 8),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        labelColor: Colors.white,
                        unselectedLabelColor: Colors.white60,
                        indicator: BoxDecoration(
                          color: AppTheme.primary,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        tabs: const [
                          Tab(text: 'Durable Tools'),
                          Tab(text: 'Consumables'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildListView(durables, isConsumable: false),
                          _buildListView(consumables, isConsumable: true),
                        ],
                      ),
                    ),
                  ],
                );
              }
              return const Center(child: Text('No supplies found.', style: TextStyle(color: Colors.white)));
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'workshop_fab',
        backgroundColor: const Color(0xFFFCAB28),
        onPressed: () => _showAddSupplyDialog(context),
        icon: const Icon(Icons.add, color: Color(0xFF2A1800), size: 26),
        label: const Text(
          'Add Supply / Tool',
          style: TextStyle(color: Color(0xFF2A1800), fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  void _showAddSupplyDialog(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    if (authState is! Authenticated) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen()));
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AddSupplyDialog(farmId: widget.farmId),
    );
  }

  Widget _buildListView(List<SupplyEntity> supplies, {required bool isConsumable}) {
    if (supplies.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(isConsumable ? Icons.inventory_2 : Icons.build, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text('No ${isConsumable ? 'Consumables' : 'Tools'} found.', style: const TextStyle(color: AppTheme.textSecondary)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: supplies.length,
      itemBuilder: (context, index) {
        final supply = supplies[index];
        final isLowInventory = isConsumable && supply.quantity < 5.0;

        return GlassCard(
          margin: const EdgeInsets.only(bottom: 12),
          padding: EdgeInsets.zero,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: isConsumable ? Colors.purple.shade100 : Colors.teal.shade100,
              child: Icon(isConsumable ? Icons.local_shipping : Icons.handyman, 
                color: isConsumable ? Colors.purple.shade700 : Colors.teal.shade700),
            ),
            title: Text(supply.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Type: ${supply.category}'),
                if (isLowInventory)
                  const Text('⚠️ Low Inventory Alert', style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isLowInventory ? Colors.red.withValues(alpha: 0.1) : AppTheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${supply.quantity} ${supply.unit}',
                style: TextStyle(
                  color: isLowInventory ? Colors.red : AppTheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
