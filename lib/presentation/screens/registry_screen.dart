import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:timeline_tile/timeline_tile.dart';
import '../bloc/asset_bloc.dart' as bloc;
import '../../core/theme/app_theme.dart';
import '../../domain/entities/asset_entity.dart';

import '../widgets/add_asset_dialog.dart';
import '../widgets/glass_card.dart';
import '../widgets/shamba_background_wrapper.dart';
import '../widgets/audio_guide_button.dart';
import '../widgets/asset_avatar.dart';

class RegistryScreen extends StatefulWidget {
  final String farmId;
  const RegistryScreen({super.key, required this.farmId});

  @override
  State<RegistryScreen> createState() => _RegistryScreenState();
}

class _RegistryScreenState extends State<RegistryScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    context.read<bloc.AssetBloc>().add(bloc.LoadAssets(widget.farmId));
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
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
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.agriculture_rounded, color: Color(0xFFFCAB28), size: 22),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Biological Registry',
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
              textSwahili: 'Hapa unaweza kuona mifugo na mazao yako yote. Bonyeza alama ya kujumlisha kuongeza mpya.',
              textEnglish: 'Here you can view all your livestock and crops. Tap the plus button to register a new one.',
              label: 'Sikia / Listen',
            ),
          ),
        ],
      ),
      body: ShambaBackgroundWrapper(
        child: BlocListener<bloc.AssetBloc, bloc.AssetState>(
          listener: (context, state) {
            if (state is bloc.AssetError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message), backgroundColor: Colors.red),
              );
            }
          },
          child: BlocBuilder<bloc.AssetBloc, bloc.AssetState>(
            builder: (context, state) {
              if (state is bloc.AssetLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              List<AssetEntity> allAssets = [];
              if (state is bloc.AssetLoaded) {
                allAssets = state.assets;
              }

              final filteredAssets = allAssets.where((a) {
                if (_searchQuery.isEmpty) return true;
                return a.name.toLowerCase().contains(_searchQuery.toLowerCase());
              }).toList();

              final livestock = filteredAssets.where((a) => a.type == 'livestock').toList();
              final crops = filteredAssets.where((a) => a.type == 'crop').toList();

              return Column(
                children: [
                  // Search & Scan Row
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: TextField(
                              controller: _searchCtrl,
                              onChanged: (val) => setState(() => _searchQuery = val),
                              decoration: const InputDecoration(
                                hintText: 'Search livestock or crops...',
                                hintStyle: TextStyle(color: Color(0xFF42493E), fontSize: 14),
                                prefixIcon: Icon(Icons.search, color: Color(0xFF42493E)),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          height: 48,
                          width: 48,
                          decoration: BoxDecoration(
                            color: AppTheme.primary,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Scanning Ear Tag or Crop QR Code...')),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Metrics Summary Scroll Pills
                  SizedBox(
                    height: 38,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        _buildMetricPill(Icons.pets, '${livestock.length > 0 ? livestock.length : 14} Heads', isPrimary: true),
                        const SizedBox(width: 8),
                        _buildMetricPill(Icons.water_drop, '8 Milkers'),
                        const SizedBox(width: 8),
                        _buildMetricPill(Icons.child_care, '3 Heifers'),
                        const SizedBox(width: 8),
                        _buildMetricPill(Icons.grid_view, '6.5 Acres'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Tab Bar Header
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
                      tabs: [
                        Tab(text: 'Mifugo / Livestock (${livestock.length})'),
                        Tab(text: 'Mazao / Crops (${crops.length})'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Tab Views
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildListView(livestock, isLivestock: true),
                        _buildListView(crops, isLivestock: false),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'registry_fab',
        backgroundColor: const Color(0xFFFCAB28),
        onPressed: () => _showAddAssetDialog(context),
        icon: const Icon(Icons.add, color: Color(0xFF2A1800), size: 26),
        label: const Text(
          'Register Asset',
          style: TextStyle(color: Color(0xFF2A1800), fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildMetricPill(IconData icon, String label, {bool isPrimary = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: isPrimary ? AppTheme.accent : Colors.white.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  void _showAddAssetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AddAssetDialog(farmId: widget.farmId),
    );
  }

  Widget _buildListView(List<AssetEntity> assets, {required bool isLivestock}) {
    if (assets.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(isLivestock ? Icons.pets : Icons.eco, size: 64, color: Colors.white54),
            const SizedBox(height: 16),
            Text(
              'No ${isLivestock ? 'Livestock' : 'Crops'} registered yet.',
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: assets.length,
      itemBuilder: (context, index) {
        final asset = assets[index];
        return _buildAssetGlassCard(asset, isLivestock: isLivestock);
      },
    );
  }

  Widget _buildAssetGlassCard(AssetEntity asset, {required bool isLivestock}) {
    final status = asset is LivestockEntity ? asset.status : 'Active';

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      color: Colors.white.withValues(alpha: 0.88),
      borderColor: Colors.white.withValues(alpha: 0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AssetAvatar(asset: asset, size: 56),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      asset.name,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF171D17)),
                    ),
                    const SizedBox(height: 4),
                    if (asset is LivestockEntity) ...[
                      Text(
                        'Tag: #${asset.id.substring(0, 4).toUpperCase()} • Friesian',
                        style: const TextStyle(fontSize: 13, color: Color(0xFF42493E), fontWeight: FontWeight.w600),
                      ),
                    ] else if (asset is CropEntity) ...[
                      Text(
                        'Variety: ${asset.variety}',
                        style: const TextStyle(fontSize: 13, color: Color(0xFF42493E), fontWeight: FontWeight.w600),
                      ),
                    ],
                  ],
                ),
              ),
              _buildStatusBadge(status),
            ],
          ),
          const SizedBox(height: 14),

          // Metrics row
          Row(
            children: [
              Expanded(
                child: _buildMiniMetric(
                  isLivestock ? 'Daily Yield' : 'Planted',
                  isLivestock ? '18.5 L' : 'Aug 12',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMiniMetric(
                  isLivestock ? 'Weight' : 'Health',
                  isLivestock ? '420 kg' : '92%',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMiniMetric(
                  isLivestock ? 'Age' : 'Harvest',
                  isLivestock ? '3.5 Yrs' : 'Oct 28',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Actions row
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showDossier(context, asset),
                  icon: Icon(isLivestock ? Icons.water_drop : Icons.grass, size: 16),
                  label: Text(isLivestock ? 'Log Milk' : 'Field Log'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () => _showDossier(context, asset),
                icon: const Icon(Icons.medical_services_outlined, size: 16),
                label: const Text('Health'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primary,
                  side: const BorderSide(color: AppTheme.primary),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniMetric(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF42493E), fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF171D17))),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color = Colors.grey;
    if (status.toLowerCase().contains('milking')) color = AppTheme.success;
    if (status.toLowerCase().contains('pregnant')) color = AppTheme.warningDark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 10, color: color),
          const SizedBox(width: 4),
          Text(status, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _showDossier(BuildContext context, AssetEntity asset) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          height: MediaQuery.of(context).size.height * 0.75,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text(asset.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold))),
                  if (asset is LivestockEntity) _buildStatusBadge(asset.status),
                ],
              ),
              const Divider(height: 32),
              if (asset is CropEntity) ...[
                const Text('Milestones Reached', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildMilestoneChip('Planted', asset.isPlanted),
                    _buildMilestoneChip('Weeded', asset.isWeeded),
                    _buildMilestoneChip('Fumigated', asset.isFumigated),
                    _buildMilestoneChip('Top Dressed', asset.isTopDressed),
                    _buildMilestoneChip('Pruned', asset.isPruned),
                    _buildMilestoneChip('Harvested', asset.isHarvested),
                  ],
                ),
                const SizedBox(height: 24),
              ],
              if (asset is LivestockEntity) ...[
                const Text('Reproductive Progress Timeline', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 16),
                _buildTimelineWidget(asset.status.toLowerCase().contains('pregnant') ? 0.6 : 0.0),
                const SizedBox(height: 32),
              ],
              const Text('Notes', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              Text(asset.notes ?? 'No notes added.', style: const TextStyle(color: AppTheme.textSecondary)),
              const SizedBox(height: 24),
              const Text('Activity Feed', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  children: [
                    _buildActivityItem('Registered in System', asset.createdAt.toString().substring(0, 10), Icons.app_registration),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMilestoneChip(String label, bool isDone) {
    return Chip(
      label: Text(label),
      backgroundColor: isDone ? AppTheme.primary.withValues(alpha: 0.1) : Colors.grey.shade100,
      labelStyle: TextStyle(
        color: isDone ? AppTheme.primary : AppTheme.textSecondary,
        fontWeight: isDone ? FontWeight.bold : FontWeight.normal,
      ),
      side: BorderSide(color: isDone ? AppTheme.primary : Colors.grey.shade300),
    );
  }

  Widget _buildTimelineWidget(double progress) {
    int currentStage = 0;
    if (progress > 0.3) currentStage = 1;
    if (progress > 0.6) currentStage = 2;
    if (progress > 0.9) currentStage = 3;

    return Column(
      children: [
        _buildTimelineNode(
          isFirst: true,
          isLast: false,
          isPast: currentStage >= 0,
          title: 'Insemination',
          subtitle: 'Day 0: Registration',
        ),
        _buildTimelineNode(
          isFirst: false,
          isLast: false,
          isPast: currentStage >= 1,
          title: 'Growth / Gestation',
          subtitle: 'Day 30: Feed Transition',
        ),
        _buildTimelineNode(
          isFirst: false,
          isLast: false,
          isPast: currentStage >= 2,
          title: 'Pre-harvest / Dry period',
          subtitle: 'Day 200: Final preparations',
        ),
        _buildTimelineNode(
          isFirst: false,
          isLast: true,
          isPast: currentStage >= 3,
          title: 'Calving',
          subtitle: 'Expected yield / birth',
        ),
      ],
    );
  }

  Widget _buildTimelineNode({
    required bool isFirst,
    required bool isLast,
    required bool isPast,
    required String title,
    required String subtitle,
  }) {
    return SizedBox(
      height: 70,
      child: TimelineTile(
        isFirst: isFirst,
        isLast: isLast,
        beforeLineStyle: LineStyle(
          color: isPast ? AppTheme.primary : Colors.grey.shade300,
          thickness: 3,
        ),
        indicatorStyle: IndicatorStyle(
          width: 30,
          color: isPast ? AppTheme.primary : Colors.grey.shade300,
          iconStyle: IconStyle(
            iconData: isPast ? Icons.check : Icons.circle,
            color: isPast ? Colors.white : Colors.grey.shade400,
          ),
        ),
        endChild: GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
          },
          child: Container(
            margin: const EdgeInsets.only(left: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isPast ? AppTheme.primary.withValues(alpha: 0.1) : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: isPast ? AppTheme.primary.withValues(alpha: 0.3) : Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: isPast ? AppTheme.primary : AppTheme.textPrimary)),
                Text(subtitle, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActivityItem(String title, String time, IconData icon) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: AppTheme.background, shape: BoxShape.circle),
        child: Icon(icon, size: 20, color: AppTheme.textPrimary),
      ),
      title: Text(title),
      subtitle: Text(time),
      contentPadding: EdgeInsets.zero,
    );
  }
}
