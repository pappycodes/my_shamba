import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:confetti/confetti.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/weather_widget.dart';
import '../bloc/farm_bloc.dart';
import '../bloc/farm_state.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';
import '../bloc/harvest_bloc.dart';
import '../bloc/asset_bloc.dart';
import '../../domain/entities/harvest_entry.dart';
import '../../core/services/sync_service.dart';
import '../../core/services/audio_feedback_service.dart';
import '../../injection_container.dart';
import '../widgets/shamba_background_wrapper.dart';
import '../widgets/audio_guide_button.dart';
import '../widgets/harvest_progress_gauge.dart';
import '../widgets/glass_card.dart';
import 'auth_screen.dart';

class HarvestHubScreen extends StatefulWidget {
  final String farmId;
  const HarvestHubScreen({super.key, required this.farmId});

  @override
  State<HarvestHubScreen> createState() => _HarvestHubScreenState();
}

class _HarvestHubScreenState extends State<HarvestHubScreen> {
  int _streakCount = 0; 
  double _morningMilkQuantityL = 0.0;
  double _afternoonMilkQuantityL = 0.0;
  double _eveningMilkQuantityL = 0.0;
  int _eggQuantity = 0;
  
  String? _selectedCowId;
  String? _selectedCowName;

  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    context.read<AssetBloc>().add(LoadAssets(widget.farmId));
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _logHarvest() {
    final authState = context.read<AuthBloc>().state;
    if (authState is! Authenticated) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen()));
      return;
    }

    if (_morningMilkQuantityL > 0) {
      context.read<HarvestBloc>().add(AddHarvest(HarvestEntry(
        id: '', 
        farmId: widget.farmId, 
        assetId: _selectedCowId,
        assetName: _selectedCowName,
        quantity: _morningMilkQuantityL, 
        type: 'Milk (Morning)', 
        date: DateTime.now()
      )));
    }
    if (_afternoonMilkQuantityL > 0) {
       context.read<HarvestBloc>().add(AddHarvest(HarvestEntry(
        id: '', 
        farmId: widget.farmId, 
        assetId: _selectedCowId,
        assetName: _selectedCowName,
        quantity: _afternoonMilkQuantityL, 
        type: 'Milk (Afternoon)', 
        date: DateTime.now()
      )));
    }
    if (_eveningMilkQuantityL > 0) {
       context.read<HarvestBloc>().add(AddHarvest(HarvestEntry(
        id: '', 
        farmId: widget.farmId, 
        assetId: _selectedCowId,
        assetName: _selectedCowName,
        quantity: _eveningMilkQuantityL, 
        type: 'Milk (Evening)', 
        date: DateTime.now()
      )));
    }
    
    if (_eggQuantity > 0) {
       context.read<HarvestBloc>().add(AddHarvest(HarvestEntry(
        id: '', 
        farmId: widget.farmId, 
        quantity: _eggQuantity.toDouble(), 
        type: 'Eggs', 
        date: DateTime.now()
      )));
    }

    // Rich Haptic & Audio Sound Cue Feedback on successful save
    AudioFeedbackService.playSuccessSaveCue('Maziwa na Mayai');
    _confettiController.play();

    setState(() {
      _streakCount++;
      _morningMilkQuantityL = 0.0;
      _afternoonMilkQuantityL = 0.0;
      _eveningMilkQuantityL = 0.0;
      _eggQuantity = 0;
      _selectedCowId = null;
      _selectedCowName = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Harvest Logged Successfully! Streak Increased 🔥'),
        backgroundColor: AppTheme.success,
      ),
    );
  }

  void _addQuantity(Function(double) updater, double val) {
    AudioFeedbackService.playAddLogCue('Maziwa');
    updater(val);
  }

  void _addEggQuantity(int val) {
    AudioFeedbackService.playAddLogCue('Mayai');
    setState(() => _eggQuantity += val);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<HarvestBloc, HarvestState>(
      listener: (context, state) {
        if (state is HarvestError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      child: BlocBuilder<FarmBloc, FarmState>(
        builder: (context, state) {
          String wardName = 'Your Farm';
          if (state is FarmSetupSuccess) {
            wardName = state.farm.ward;
          }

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
                        'Daily Harvest Hub',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              leading: IconButton(
                icon: const Icon(Icons.menu, color: Colors.white),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.cloud_sync, color: Colors.white),
                  tooltip: 'Sync Offline Data',
                  onPressed: () async {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Syncing offline data to Cloud...')),
                    );
                    final result = await sl<SyncService>().syncLocalChanges();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(result.totalSynced > 0
                              ? 'Synced ${result.totalSynced} items to Cloud ☁️'
                              : 'All data is up to date ☁️'),
                          backgroundColor: AppTheme.success,
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
            body: ShambaBackgroundWrapper(
              child: Stack(
                children: [
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const [
                            Expanded(
                              child: Text(
                                'Habari Mkulima! 👨‍🌾',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  shadows: [
                                    Shadow(color: Colors.black54, blurRadius: 8, offset: Offset(0, 2)),
                                  ],
                                ),
                              ),
                            ),
                            AudioGuideButton(
                              textSwahili: 'Karibu my shamba! Hapa unaweza kupima maziwa, kuangalia hali ya hewa, na kusajili mazao yako.',
                              textEnglish: 'Welcome to my shamba! Here you can log daily milk, check weather forecasts, and register your crops.',
                              label: 'Sikia / Listen',
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        WeatherWidget(ward: wardName),

                        const SizedBox(height: 16),

                        HarvestProgressGauge(
                          currentMilk: _morningMilkQuantityL + _afternoonMilkQuantityL + _eveningMilkQuantityL,
                          currentEggs: _eggQuantity.toDouble(),
                        ),

                        const SizedBox(height: 16),
                        _buildStreakWidget(),

                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const [
                            Expanded(
                              child: Text(
                                'Pima Maziwa & Mayai / Quick Log',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  shadows: [
                                    Shadow(color: Colors.black54, blurRadius: 8, offset: Offset(0, 2)),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(width: 8),
                            AudioGuideButton(
                              textSwahili: 'Bonyeza alama ya kujumlisha au kupunguza kupima maziwa au mayai ya leo.',
                              textEnglish: 'Tap plus or minus to quickly log today milk or eggs.',
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                      
                      _buildCowSelector(),

                      const SizedBox(height: 16),

                      _buildQuickLogCard(
                        title: 'Morning Milk (L)',
                        icon: Icons.water_drop,
                        color: Colors.blue.shade100,
                        quantity: _morningMilkQuantityL,
                        onAdd: (val) => _addQuantity((v) => setState(() => _morningMilkQuantityL += v), val),
                        onRemove: () {
                          HapticFeedback.lightImpact();
                          setState(
                            () => _morningMilkQuantityL = _morningMilkQuantityL > 0
                                ? _morningMilkQuantityL - 0.1
                                : 0,
                          );
                        },
                      ),

                      const SizedBox(height: 16),
                      _buildQuickLogCard(
                        title: 'Afternoon Milk (L)',
                        icon: Icons.water_drop,
                        color: Colors.yellow.shade100,
                        quantity: _afternoonMilkQuantityL,
                        onAdd: (val) => _addQuantity((v) => setState(() => _afternoonMilkQuantityL += v), val),
                        onRemove: () {
                          HapticFeedback.lightImpact();
                          setState(
                            () => _afternoonMilkQuantityL = _afternoonMilkQuantityL > 0
                                ? _afternoonMilkQuantityL - 0.1
                                : 0,
                          );
                        },
                      ),

                      const SizedBox(height: 16),
                      _buildQuickLogCard(
                        title: 'Evening Milk (L)',
                        icon: Icons.water_drop,
                        color: Colors.orange.shade100,
                        quantity: _eveningMilkQuantityL,
                        onAdd: (val) => _addQuantity((v) => setState(() => _eveningMilkQuantityL += v), val),
                        onRemove: () {
                          HapticFeedback.lightImpact();
                          setState(
                            () => _eveningMilkQuantityL = _eveningMilkQuantityL > 0
                                ? _eveningMilkQuantityL - 0.1
                                : 0,
                          );
                        },
                      ),

                      const SizedBox(height: 16),

                      _buildEggLogCard(),

                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.check),
                          label: const Text(
                            'Save Daily Log',
                            style: TextStyle(fontSize: 18),
                          ),
                          onPressed: ((_morningMilkQuantityL > 0 || _afternoonMilkQuantityL > 0 || _eveningMilkQuantityL > 0) && _selectedCowId != null) || (_eggQuantity > 0)
                              ? _logHarvest
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.center,
                  child: ConfettiWidget(
                    confettiController: _confettiController,
                    blastDirectionality: BlastDirectionality.explosive,
                    shouldLoop: false,
                    colors: const [Colors.green, Colors.blue, Colors.pink, Colors.orange, Colors.purple],
                  ),
                ),
              ],
            ),
          ),
        );
        },
      ),
    );
  }

  Widget _buildCowSelector() {
    return BlocBuilder<AssetBloc, AssetState>(
      builder: (context, state) {
        if (state is AssetLoaded) {
          final cows = state.assets.where((a) => a.type == 'livestock').toList();
          if (cows.isEmpty) return const Text('No cows found. Add one in Registry.', style: TextStyle(color: Colors.red, fontSize: 12));
          
          return GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedCowId,
                isExpanded: true,
                hint: const Text('Select Cow to Log Milk', style: TextStyle(fontWeight: FontWeight.bold)),
                items: cows.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold)))).toList(),
                onChanged: (val) {
                  final cow = cows.firstWhere((c) => c.id == val);
                  setState(() {
                    _selectedCowId = val;
                    _selectedCowName = cow.name;
                  });
                },
              ),
            ),
          );
        }
        return const LinearProgressIndicator();
      },
    );
  }

  Widget _buildStreakWidget() {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      color: AppTheme.primary.withValues(alpha: 0.88),
      borderColor: Colors.white.withValues(alpha: 0.4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.local_fire_department_rounded, color: Color(0xFFFFB956), size: 24),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        '${_streakCount > 0 ? _streakCount : 5} Day Harvest Streak!',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Consistency is key to a bountiful farm.',
                  style: TextStyle(fontSize: 13, color: Colors.white70, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 28),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertsCarousel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
            Text(
              'SMART FARM ALERTS',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.1,
                shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
              ),
            ),
            Text(
              'View All',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                decoration: TextDecoration.underline,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 84,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _buildAlertCardItem(
                icon: Icons.vaccines_rounded,
                title: 'Vaccination Alert',
                message: 'Daisy (Cow #01) is due for her annual FMD shot tomorrow.',
                color: Colors.red,
              ),
              _buildAlertCardItem(
                icon: Icons.inventory_2_rounded,
                title: 'Low Feed Stock',
                message: 'Dairy Meal is below 10kg. Schedule a restock.',
                color: Colors.amber.shade800,
              ),
              _buildAlertCardItem(
                icon: Icons.health_and_safety_rounded,
                title: 'Health Check',
                message: 'Poultry water consumption is optimal today.',
                color: AppTheme.primary,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAlertCardItem({
    required IconData icon,
    required String title,
    required String message,
    required Color color,
  }) {
    return GlassCard(
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(12),
      color: Colors.white.withValues(alpha: 0.85),
      borderColor: color.withValues(alpha: 0.4),
      child: SizedBox(
        width: 270,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF171D17)),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    message,
                    style: const TextStyle(fontSize: 11, color: Color(0xFF42493E)),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickLogCard({
    required String title,
    required IconData icon,
    required Color color,
    required double quantity,
    required Function(double) onAdd,
    required VoidCallback onRemove,
  }) {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                const SizedBox(height: 6),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                          icon: const Icon(Icons.remove_circle_outline, size: 22),
                          onPressed: onRemove,
                          color: AppTheme.textSecondary,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4.0),
                          child: Text(
                            quantity.toStringAsFixed(1),
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ),
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                          icon: const Icon(Icons.add_circle_outline, size: 22),
                          onPressed: () => onAdd(0.1),
                          color: AppTheme.primary,
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ActionChip(
                          label: const Text('+0.1L'),
                          onPressed: () => onAdd(0.1),
                          backgroundColor: Colors.white.withValues(alpha: 0.7),
                          padding: EdgeInsets.zero,
                          labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                          visualDensity: VisualDensity.compact,
                        ),
                        const SizedBox(width: 4),
                        ActionChip(
                          label: const Text('+1L'),
                          onPressed: () => onAdd(1.0),
                          backgroundColor: AppTheme.primary.withValues(alpha: 0.15),
                          padding: EdgeInsets.zero,
                          labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primary),
                          visualDensity: VisualDensity.compact,
                        ),
                        const SizedBox(width: 4),
                        ActionChip(
                          label: const Text('+5L'),
                          onPressed: () => onAdd(5.0),
                          backgroundColor: AppTheme.primary,
                          padding: EdgeInsets.zero,
                          labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEggLogCard() {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.brown.shade100, borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.egg, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Egg Harvest', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                const SizedBox(height: 6),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                          icon: const Icon(Icons.remove_circle_outline, size: 22),
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            setState(() => _eggQuantity = _eggQuantity > 0 ? _eggQuantity - 1 : 0);
                          },
                          color: AppTheme.textSecondary,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6.0),
                          child: Text('$_eggQuantity Pcs', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.accent)),
                        ),
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                          icon: const Icon(Icons.add_circle_outline, size: 22),
                          onPressed: () => _addEggQuantity(1),
                          color: AppTheme.accent,
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ActionChip(
                          label: const Text('+1'),
                          onPressed: () => _addEggQuantity(1),
                          backgroundColor: Colors.white.withValues(alpha: 0.7),
                          padding: EdgeInsets.zero,
                          labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                          visualDensity: VisualDensity.compact,
                        ),
                        const SizedBox(width: 4),
                        ActionChip(
                          label: const Text('+5'),
                          onPressed: () => _addEggQuantity(5),
                          backgroundColor: AppTheme.accent.withValues(alpha: 0.15),
                          padding: EdgeInsets.zero,
                          labelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.accent),
                          visualDensity: VisualDensity.compact,
                        ),
                        const SizedBox(width: 4),
                        ActionChip(
                          label: const Text('+10'),
                          onPressed: () => _addEggQuantity(10),
                          backgroundColor: AppTheme.accent,
                          padding: EdgeInsets.zero,
                          labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
