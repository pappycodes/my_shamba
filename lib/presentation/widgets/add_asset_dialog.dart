import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/utils/inputs_parser.dart';
import '../../domain/entities/asset_entity.dart';
import '../bloc/asset_bloc.dart';
import '../bloc/calendar_bloc.dart';
import '../bloc/calendar_event.dart';
import '../../core/theme/app_theme.dart';
import 'audio_guide_button.dart';

class AddAssetDialog extends StatefulWidget {
  final String farmId;
  const AddAssetDialog({super.key, required this.farmId});

  @override
  State<AddAssetDialog> createState() => _AddAssetDialogState();
}

class _AddAssetDialogState extends State<AddAssetDialog> {
  final _nameCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  String _selectedType = 'Livestock';
  String? _selectedCategory;
  String? _selectedSubcategory;
  String? _selectedItem;
  String? _selectedVariety;
  String? _selectedStatus;
  String? _imagePath;

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (image != null) {
        setState(() {
          _imagePath = image.path;
        });
      }
    } catch (_) {}
  }

  // Crop Milestones
  bool _isPlanted = true;
  bool _isWeeded = false;
  bool _isFumigated = false;
  bool _isTopDressed = false;
  bool _isPruned = false;
  bool _isHarvested = false;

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
        _selectedCategory = 'Livestock';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const AlertDialog(
        content: SizedBox(
            height: 100, child: Center(child: CircularProgressIndicator())),
      );
    }

    List<String> subcategories =
        InputsParser.getSubcategories(_parsedData, _selectedCategory ?? 'Livestock');
    List<String> items = [];
    if (_selectedSubcategory != null) {
      items = InputsParser.getItems(
          _parsedData, _selectedCategory!, _selectedSubcategory!);
    }

    List<String> varieties = [];
    if (_selectedItem != null) {
      varieties = InputsParser.getVarieties(_parsedData, _selectedCategory!,
          _selectedSubcategory!, _selectedItem!);
    }

    return AlertDialog(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: const [
          Expanded(
            child: Text(
              'Weka Rasilimali / Add Asset',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: 8),
          AudioGuideButton(
            textSwahili: 'Sajili mifugo au mazao yako kwa kuchagua picha au kuandika jina.',
            textEnglish: 'Register your livestock or crops by selecting a picture or typing a name.',
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Chagua Aina / Choose Type:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textSecondary)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCategory = 'Livestock';
                        _selectedType = 'Livestock';
                        _selectedSubcategory = null;
                        _selectedItem = null;
                        _selectedVariety = null;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _selectedCategory == 'Livestock' ? AppTheme.primary.withValues(alpha: 0.15) : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _selectedCategory == 'Livestock' ? AppTheme.primary : Colors.grey.shade300,
                          width: _selectedCategory == 'Livestock' ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        children: const [
                          Icon(Icons.pets, size: 36, color: AppTheme.primary),
                          SizedBox(height: 4),
                          Text('🐮 Mifugo\n(Livestock)', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCategory = 'Crops';
                        _selectedType = 'Crops';
                        _selectedSubcategory = null;
                        _selectedItem = null;
                        _selectedVariety = null;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _selectedCategory == 'Crops' ? Colors.green.shade100 : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _selectedCategory == 'Crops' ? Colors.green.shade700 : Colors.grey.shade300,
                          width: _selectedCategory == 'Crops' ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.grass, size: 36, color: Colors.green.shade700),
                          const SizedBox(height: 4),
                          const Text('🌾 Mazao\n(Crops)', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameCtrl,
              decoration:
                  const InputDecoration(labelText: 'Jina / Name (e.g. Cow Mary, Shamba #1)'),
            ),
            const SizedBox(height: 16),
            if (subcategories.isNotEmpty)
              DropdownButtonFormField<String>(
                initialValue: _selectedSubcategory,
                items: subcategories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedSubcategory = val;
                    _selectedItem = null;
                    _selectedVariety = null;
                  });
                },
                decoration: const InputDecoration(labelText: 'Subcategory'),
                isExpanded: true,
              ),
            const SizedBox(height: 16),
            if (items.isNotEmpty)
              DropdownButtonFormField<String>(
                initialValue: _selectedItem,
                items: items
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedItem = val;
                    _selectedVariety = null;
                  });
                },
                decoration: const InputDecoration(labelText: 'Item'),
                isExpanded: true,
              ),
            const SizedBox(height: 16),
            if (varieties.isNotEmpty)
              DropdownButtonFormField<String>(
                initialValue: _selectedVariety,
                items: varieties
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedVariety = val;
                  });
                },
                decoration: InputDecoration(
                    labelText: _selectedType == 'Livestock'
                        ? 'Breed/Type'
                        : 'Variety'),
                isExpanded: true,
              ),
            if (_selectedType == 'Livestock') ...[
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedStatus,
                items: const [
                  DropdownMenuItem(value: 'Healthy', child: Text('Healthy')),
                  DropdownMenuItem(value: 'Pregnant', child: Text('Pregnant')),
                  DropdownMenuItem(value: 'Milking', child: Text('Milking')),
                  DropdownMenuItem(value: 'Sick', child: Text('Sick')),
                ],
                onChanged: (val) {
                  setState(() {
                    _selectedStatus = val;
                  });
                },
                decoration:
                    const InputDecoration(labelText: 'Status (Optional)'),
              ),
            ],
            if (_selectedType == 'Crops') ...[
              const SizedBox(height: 16),
              const Text('Crops Milestones:', style: TextStyle(fontWeight: FontWeight.bold)),
              CheckboxListTile(
                title: const Text('Planted'),
                value: _isPlanted,
                onChanged: (val) => setState(() => _isPlanted = val!),
                dense: true,
                controlAffinity: ListTileControlAffinity.leading,
              ),
              CheckboxListTile(
                title: const Text('Weeded'),
                value: _isWeeded,
                onChanged: (val) => setState(() => _isWeeded = val!),
                dense: true,
                controlAffinity: ListTileControlAffinity.leading,
              ),
              CheckboxListTile(
                title: const Text('Fumigated'),
                value: _isFumigated,
                onChanged: (val) => setState(() => _isFumigated = val!),
                dense: true,
                controlAffinity: ListTileControlAffinity.leading,
              ),
              CheckboxListTile(
                title: const Text('Top Dressed'),
                value: _isTopDressed,
                onChanged: (val) => setState(() => _isTopDressed = val!),
                dense: true,
                controlAffinity: ListTileControlAffinity.leading,
              ),
              CheckboxListTile(
                title: const Text('Pruned'),
                value: _isPruned,
                onChanged: (val) => setState(() => _isPruned = val!),
                dense: true,
                controlAffinity: ListTileControlAffinity.leading,
              ),
              CheckboxListTile(
                title: const Text('Harvested'),
                value: _isHarvested,
                onChanged: (val) => setState(() => _isHarvested = val!),
                dense: true,
                controlAffinity: ListTileControlAffinity.leading,
              ),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: _notesCtrl,
              decoration: const InputDecoration(labelText: 'Notes (Optional)'),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            Center(
              child: InkWell(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                    ),
                    builder: (_) => Container(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('Weka Picha / Select Photo', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.pop(context);
                                  _pickImage(ImageSource.camera);
                                },
                                icon: const Icon(Icons.camera_alt_rounded),
                                label: const Text('Kamera / Camera'),
                              ),
                              ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.pop(context);
                                  _pickImage(ImageSource.gallery);
                                },
                                icon: const Icon(Icons.photo_library_rounded),
                                label: const Text('Matunzio / Gallery'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
                child: _imagePath != null
                    ? Stack(
                        alignment: Alignment.topRight,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.file(
                              File(_imagePath!),
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                            ),
                          ),
                          InkWell(
                            onTap: () => setState(() => _imagePath = null),
                            child: Container(
                              margin: const EdgeInsets.all(4),
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close, color: Colors.white, size: 16),
                            ),
                          ),
                        ],
                      )
                    : Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(Icons.add_a_photo_rounded, color: AppTheme.primary),
                              SizedBox(width: 8),
                              Text('📷 Piga Picha / Add Photo', style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            if (_nameCtrl.text.isEmpty) return;

            AssetEntity newAsset;
            if (_selectedType == 'Livestock') {
              newAsset = LivestockEntity(
                id: '', // Generated by repo
                farmId: widget.farmId,
                name: _nameCtrl.text,
                createdAt: DateTime.now(),
                status: _selectedStatus ?? 'Healthy',
                notes: _notesCtrl.text.isNotEmpty ? _notesCtrl.text : null,
                imageUrl: _imagePath,
              );
            } else {
              newAsset = CropEntity(
                id: '',
                farmId: widget.farmId,
                name: _nameCtrl.text,
                createdAt: DateTime.now(),
                variety: _selectedVariety ?? _selectedItem ?? 'Standard',
                notes: _notesCtrl.text.isNotEmpty ? _notesCtrl.text : null,
                imageUrl: _imagePath,
                isPlanted: _isPlanted,
                isWeeded: _isWeeded,
                isFumigated: _isFumigated,
                isTopDressed: _isTopDressed,
                isPruned: _isPruned,
                isHarvested: _isHarvested,
              );
            }

            context.read<AssetBloc>().add(AddAsset(newAsset));

            // Trigger Smart Diary Roadmap Generation
            if (_selectedType == 'Livestock' && _selectedSubcategory != null && _selectedItem != null) {
              context.read<CalendarBloc>().add(GenerateLivestockRoadmap(
                animal: newAsset as LivestockEntity,
                mainCategory: _selectedSubcategory!.toLowerCase(),
                subCategory: _selectedItem!.toLowerCase().replaceAll(' ', '_'),
                birthDate: DateTime.now(), // Assuming birth date is now if adding new
              ));
            } else if (_selectedType == 'Crops' && _selectedSubcategory != null) {
               context.read<CalendarBloc>().add(GenerateCropRoadmap(
                crop: newAsset as CropEntity,
                category: _selectedSubcategory!.toLowerCase().replaceAll(' ', '_'),
                plantingDate: DateTime.now(),
              ));
            }

            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('Asset Added! Roadmap Generated 🚀'), backgroundColor: AppTheme.primary));
            Navigator.pop(context);
          },
          child: const Text('Save'),
        )
      ],
    );
  }
}
