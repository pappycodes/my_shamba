import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/inputs_parser.dart';
import '../../domain/entities/supply_entity.dart';
import '../bloc/supply_bloc.dart';
import '../bloc/supply_event.dart';
import '../bloc/supply_state.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';
import '../widgets/glass_card.dart';
import '../widgets/shamba_background_wrapper.dart';
import 'auth_screen.dart';

import '../widgets/audio_guide_button.dart';

class ProductsScreen extends StatefulWidget {
  final String farmId;
  const ProductsScreen({super.key, required this.farmId});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    context.read<SupplyBloc>().add(LoadSupplies(widget.farmId));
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
              Icon(Icons.inventory_2_rounded, color: Color(0xFFFCAB28), size: 22),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Products & Workshop',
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
              textSwahili: 'Duka la mazao na akiba. Hapa unaweza kuona maziwa, mayai, na pembejeo zote.',
              textEnglish: 'Products and workshop store. Manage farm produce and input inventory.',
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
              if (state is SupplyLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              List<SupplyEntity> allItems = [];
              if (state is SupplyLoaded) {
                allItems = state.supplies;
              }

              final filteredItems = allItems.where((s) {
                if (_searchQuery.isEmpty) return true;
                return s.name.toLowerCase().contains(_searchQuery.toLowerCase());
              }).toList();

              final produce = filteredItems.where((s) => s.category.toLowerCase() == 'produce' || s.category.toLowerCase() == 'crops').toList();
              final inputs = filteredItems.where((s) => s.category.toLowerCase() == 'input' || s.category.toLowerCase() == 'tool' || s.category.toLowerCase() == 'consumable').toList();

              return Column(
                children: [
                  // Search Bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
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
                          hintText: 'Search products, seeds, feeds, tools...',
                          hintStyle: TextStyle(color: Color(0xFF42493E), fontSize: 14),
                          prefixIcon: Icon(Icons.search, color: Color(0xFF42493E)),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Tab Bar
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
                        Tab(text: 'Farm Products'),
                        Tab(text: 'Workshop & Inputs'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Tab Views
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildProduceView(produce),
                        _buildInputsView(inputs),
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
        heroTag: 'products_fab',
        backgroundColor: const Color(0xFFFCAB28),
        onPressed: () => _showAddProductDialog(context),
        icon: const Icon(Icons.add, color: Color(0xFF2A1800), size: 26),
        label: const Text(
          'Add Product / Tool',
          style: TextStyle(color: Color(0xFF2A1800), fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildProduceView(List<SupplyEntity> items) {
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: GlassCard(
          padding: const EdgeInsets.all(24),
          color: Colors.white.withValues(alpha: 0.88),
          borderColor: Colors.white.withValues(alpha: 0.5),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.agriculture_rounded, size: 48, color: AppTheme.primary),
                SizedBox(height: 12),
                Text('No farm produce registered', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF171D17))),
                SizedBox(height: 4),
                Text('Tap "Add Product / Tool" below to log milk, eggs, or crops harvest.', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: Color(0xFF42493E))),
              ],
            ),
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return _buildProductCard(item.name, '${item.quantity} ${item.unit} in Stock', 'Market Price', Icons.agriculture, isProduce: true);
      },
    );
  }

  Widget _buildInputsView(List<SupplyEntity> items) {
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: GlassCard(
          padding: const EdgeInsets.all(24),
          color: Colors.white.withValues(alpha: 0.88),
          borderColor: Colors.white.withValues(alpha: 0.5),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.build_rounded, size: 48, color: AppTheme.accent),
                SizedBox(height: 12),
                Text('No workshop inputs or tools logged', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF171D17))),
                SizedBox(height: 4),
                Text('Tap "Add Product / Tool" below to log feeds, fertilizers, or tools.', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: Color(0xFF42493E))),
              ],
            ),
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final isLow = item.quantity < 5;
        return _buildProductCard(item.name, '${item.quantity} ${item.unit} in Stock', isLow ? 'Low Stock Warning ⚠️' : 'General Store', Icons.build, isProduce: false, isLow: isLow);
      },
    );
  }

  Widget _buildSampleProduceGrid() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildProductCard('Fresh Milk', '45 Liters in Stock', 'Price: KSh 70/L', Icons.water_drop, isProduce: true),
        const SizedBox(height: 12),
        _buildProductCard('Organic Poultry Eggs', '12 Trays in Stock', 'Price: KSh 380/Tray', Icons.egg, isProduce: true),
        const SizedBox(height: 12),
        _buildProductCard('Hybrid Maize Grain', '50 Bags in Stock', 'Price: KSh 3,200/Bag', Icons.grain, isProduce: true),
      ],
    );
  }

  Widget _buildSampleInputsGrid() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildProductCard('Dairy Meal Feed', '15 Bags in Stock', 'Low Stock Warning ⚠️', Icons.grass, isProduce: false, isLow: true),
        const SizedBox(height: 12),
        _buildProductCard('NPK Fertilizer', '8 Bags in Stock', 'General Input Store', Icons.eco, isProduce: false),
        const SizedBox(height: 12),
        _buildProductCard('Milking Machine', '2 Units in Stock', 'Includes Spare Parts Kit', Icons.precision_manufacturing, isProduce: false),
      ],
    );
  }

  Widget _buildProductCard(String title, String qty, String priceSubtitle, IconData icon, {required bool isProduce, bool isLow = false}) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      color: Colors.white.withValues(alpha: 0.88),
      borderColor: isLow ? Colors.red.withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isLow ? Colors.red.shade100 : (isProduce ? AppTheme.primary.withValues(alpha: 0.15) : AppTheme.accent.withValues(alpha: 0.15)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isLow ? 'Low Stock' : 'In Stock',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isLow ? Colors.red.shade900 : (isProduce ? AppTheme.primary : AppTheme.accent),
                  ),
                ),
              ),
              Icon(icon, color: isProduce ? AppTheme.primary : AppTheme.accent, size: 24),
            ],
          ),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF171D17))),
          const SizedBox(height: 4),
          Text(qty, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF42493E))),
          const SizedBox(height: 2),
          Text(priceSubtitle, style: TextStyle(fontSize: 12, color: isLow ? Colors.red : const Color(0xFF72796E), fontWeight: isLow ? FontWeight.bold : FontWeight.normal)),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: () {},
            icon: Icon(isProduce ? Icons.shopping_cart_checkout : Icons.add_business, size: 18),
            label: Text(isProduce ? 'Sell Produce' : 'Restock Item'),
            style: ElevatedButton.styleFrom(
              backgroundColor: isProduce ? AppTheme.primary : AppTheme.accent,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 44),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddProductDialog(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    if (authState is! Authenticated) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen()));
      return;
    }

    showDialog(
      context: context,
      builder: (context) => _AddProductDialog(farmId: widget.farmId),
    );
  }
}

class _AddProductDialog extends StatefulWidget {
  final String farmId;
  const _AddProductDialog({required this.farmId});

  @override
  State<_AddProductDialog> createState() => _AddProductDialogState();
}

class _AddProductDialogState extends State<_AddProductDialog> {
  final _qtyCtrl = TextEditingController();
  String _selectedTab = 'Produce';
  String? _selectedCategory;
  String? _selectedSubcategory;
  String? _selectedItem;
  List<dynamic> _parsedData = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await InputsParser.parseInputs();
    if (mounted) {
      setState(() {
        _parsedData = data;
        _isLoading = false;
        _selectedCategory = 'Crops';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const AlertDialog(content: SizedBox(height: 100, child: Center(child: CircularProgressIndicator())));

    final categories = _selectedTab == 'Produce' ? ['Crops'] : ['Agricultural Inputs'];
    List<String> subcategories = InputsParser.getSubcategories(_parsedData, _selectedCategory ?? categories.first);
    List<String> items = [];
    if (_selectedSubcategory != null) {
      items = InputsParser.getItems(_parsedData, _selectedCategory ?? categories.first, _selectedSubcategory!);
    }

    return AlertDialog(
      title: const Text('Add Inventory'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _selectedTab,
              items: const [
                DropdownMenuItem(value: 'Produce', child: Text('Produce (Grains/Cereals)')),
                DropdownMenuItem(value: 'Input', child: Text('Farm Input (Fertilizer/Seed)')),
              ],
              onChanged: (val) {
                setState(() {
                  _selectedTab = val!;
                  _selectedCategory = _selectedTab == 'Produce' ? 'Crops' : 'Agricultural Inputs';
                  _selectedSubcategory = null;
                  _selectedItem = null;
                });
              },
              decoration: const InputDecoration(labelText: 'Inventory Type'),
            ),
            const SizedBox(height: 16),
            if (subcategories.isNotEmpty)
              DropdownButtonFormField<String>(
                initialValue: _selectedSubcategory,
                items: subcategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (val) => setState(() { _selectedSubcategory = val; _selectedItem = null; }),
                decoration: const InputDecoration(labelText: 'Subcategory'),
                isExpanded: true,
              ),
            const SizedBox(height: 16),
            if (items.isNotEmpty)
              DropdownButtonFormField<String>(
                initialValue: _selectedItem,
                items: items.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (val) => setState(() => _selectedItem = val),
                decoration: const InputDecoration(labelText: 'Item'),
                isExpanded: true,
              ),
            const SizedBox(height: 16),
            TextField(controller: _qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quantity')),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            if (_selectedItem == null || _qtyCtrl.text.isEmpty) return;
            final qty = double.tryParse(_qtyCtrl.text) ?? 0.0;
            final newSupply = SupplyEntity(id: '', farmId: widget.farmId, name: _selectedItem!, category: _selectedTab, quantity: qty, unit: 'Units');
            context.read<SupplyBloc>().add(AddSupply(newSupply));
            Navigator.pop(context);
          },
          child: const Text('Save'),
        )
      ],
    );
  }
}
