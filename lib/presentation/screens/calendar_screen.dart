import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../bloc/calendar_bloc.dart';
import '../bloc/calendar_event.dart';
import '../bloc/calendar_state.dart';
import '../../domain/entities/calendar_entry_entity.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';
import '../widgets/glass_card.dart';
import '../widgets/shamba_background_wrapper.dart';
import '../widgets/audio_guide_button.dart';
import 'auth_screen.dart';

class CalendarScreen extends StatefulWidget {
  final String farmId;
  const CalendarScreen({super.key, required this.farmId});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  String _selectedFilter = 'All Tasks';

  final List<String> _filters = [
    'All Tasks',
    'Livestock Due Dates',
    'Crop Activities',
    'Finances',
  ];

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    context.read<CalendarBloc>().add(LoadCalendar(widget.farmId));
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
              Icon(Icons.calendar_month_rounded, color: Color(0xFFFCAB28), size: 22),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Farm Calendar',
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
              textSwahili: 'Daftari la tarehe za shamba. Hapa unaweza kupanga shughuli na kuweka vikumbusho.',
              textEnglish: 'Farm activities calendar. Schedule tasks and set reminders.',
            ),
          ),
        ],
      ),
      body: ShambaBackgroundWrapper(
        child: BlocListener<CalendarBloc, CalendarState>(
          listener: (context, state) {
            if (state is CalendarError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message), backgroundColor: Colors.red),
              );
            }
          },
          child: BlocBuilder<CalendarBloc, CalendarState>(
            builder: (context, state) {
              if (state is CalendarLoading) return const Center(child: CircularProgressIndicator());

              List<CalendarEntryEntity> entries = [];
              if (state is CalendarLoaded) {
                entries = state.entries;
              }

              List<CalendarEntryEntity> filteredEntries = entries;
              if (_selectedFilter == 'Livestock Due Dates') {
                filteredEntries = entries.where((e) => e.isDueDate || e.title.toLowerCase().contains('cow') || e.title.toLowerCase().contains('shot')).toList();
              } else if (_selectedFilter == 'Crop Activities') {
                filteredEntries = entries.where((e) => e.title.toLowerCase().contains('field') || e.title.toLowerCase().contains('crop') || e.title.toLowerCase().contains('fertilizer')).toList();
              } else if (_selectedFilter == 'Finances') {
                filteredEntries = entries.where((e) => e.title.toLowerCase().contains('sale') || e.title.toLowerCase().contains('milk delivery') || e.title.toLowerCase().contains('payment')).toList();
              }

              final selectedDayEntries = filteredEntries.where((e) => isSameDay(e.date, _selectedDay)).toList();

              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Filter Chips Bar
                    SizedBox(
                      height: 40,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _filters.length,
                        itemBuilder: (context, index) {
                          final filter = _filters[index];
                          final isSelected = filter == _selectedFilter;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: FilterChip(
                              label: Text(
                                filter,
                                style: TextStyle(
                                  color: isSelected ? Colors.white : Colors.white70,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                  fontSize: 13,
                                ),
                              ),
                              selected: isSelected,
                              onSelected: (selected) {
                                setState(() => _selectedFilter = filter);
                              },
                              backgroundColor: Colors.white.withValues(alpha: 0.2),
                              selectedColor: AppTheme.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                                side: BorderSide(
                                  color: isSelected ? AppTheme.primary : Colors.white.withValues(alpha: 0.3),
                                ),
                              ),
                              showCheckmark: false,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Calendar Grid Card
                    GlassCard(
                      padding: const EdgeInsets.all(12),
                      color: Colors.white.withValues(alpha: 0.85),
                      borderColor: Colors.white.withValues(alpha: 0.5),
                      child: TableCalendar(
                        firstDay: DateTime.utc(2020, 1, 1),
                        lastDay: DateTime.utc(2030, 12, 31),
                        focusedDay: _focusedDay,
                        selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                        onDaySelected: (selectedDay, focusedDay) {
                          setState(() {
                            _selectedDay = selectedDay;
                            _focusedDay = focusedDay;
                          });
                        },
                        headerStyle: HeaderStyle(
                          formatButtonVisible: false,
                          titleCentered: true,
                          titleTextStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF171D17)),
                          leftChevronIcon: const Icon(Icons.chevron_left, color: Color(0xFF171D17)),
                          rightChevronIcon: const Icon(Icons.chevron_right, color: Color(0xFF171D17)),
                        ),
                        daysOfWeekStyle: const DaysOfWeekStyle(
                          weekdayStyle: TextStyle(color: Color(0xFF42493E), fontWeight: FontWeight.bold),
                          weekendStyle: TextStyle(color: Color(0xFF835400), fontWeight: FontWeight.bold),
                        ),
                        calendarStyle: CalendarStyle(
                          defaultTextStyle: const TextStyle(color: Color(0xFF171D17), fontWeight: FontWeight.w600),
                          weekendTextStyle: const TextStyle(color: Color(0xFF835400), fontWeight: FontWeight.w600),
                          selectedDecoration: const BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle),
                          todayDecoration: BoxDecoration(color: const Color(0xFFFCAB28).withValues(alpha: 0.8), shape: BoxShape.circle),
                          markerDecoration: const BoxDecoration(color: Color(0xFFFCAB28), shape: BoxShape.circle),
                        ),
                        eventLoader: (day) {
                          return entries.where((e) => isSameDay(e.date, day)).toList();
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Section Title
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Activities & Due Dates (${_selectedDay != null ? DateFormat('MMM d').format(_selectedDay!) : 'Today'})',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            shadows: [Shadow(color: Colors.black54, blurRadius: 6, offset: Offset(0, 2))],
                          ),
                        ),
                        TextButton(
                          onPressed: () {},
                          child: const Text('See all', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Activities List
                    if (selectedDayEntries.isEmpty) ...[
                      _buildSampleActivities(),
                    ] else ...[
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: selectedDayEntries.length,
                        itemBuilder: (context, index) {
                          final entry = selectedDayEntries[index];
                          return _buildActivityCard(entry);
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
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'calendar_fab',
        backgroundColor: const Color(0xFFFCAB28),
        onPressed: () => _showAddEntryDialog(context),
        child: const Icon(Icons.add, color: Color(0xFF2A1800), size: 30),
      ),
    );
  }

  Widget _buildSampleActivities() {
    return Column(
      children: [
        _buildActivityCardItem(
          icon: Icons.vaccines,
          iconBg: Colors.red.shade100,
          iconColor: Colors.red.shade900,
          title: 'Vaccination Alert',
          subtitle: '⚠️ Due Tomorrow - Daisy Cow #01 FMD Shot',
          priorityTag: 'High Priority',
        ),
        const SizedBox(height: 10),
        _buildActivityCardItem(
          icon: Icons.eco,
          iconBg: Colors.green.shade100,
          iconColor: Colors.green.shade900,
          title: 'Field Activity',
          subtitle: 'Fertilizer Application - Maize Field Block B',
        ),
        const SizedBox(height: 10),
        _buildActivityCardItem(
          icon: Icons.local_shipping,
          iconBg: Colors.amber.shade100,
          iconColor: Colors.amber.shade900,
          title: 'Market Sale',
          subtitle: 'Bulk Milk Delivery to Co-op',
        ),
      ],
    );
  }

  Widget _buildActivityCard(CalendarEntryEntity entry) {
    Color iconBg = entry.isDueDate ? Colors.red.shade100 : Colors.green.shade100;
    Color iconColor = entry.isDueDate ? Colors.red.shade900 : Colors.green.shade900;
    IconData icon = entry.isDueDate ? Icons.vaccines : Icons.event_note;

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      color: Colors.white.withValues(alpha: 0.88),
      borderColor: Colors.white.withValues(alpha: 0.5),
      child: Row(
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      entry.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF171D17),
                        decoration: entry.isCompleted ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if (entry.isDueDate) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: Colors.red.shade700, borderRadius: BorderRadius.circular(4)),
                        child: const Text('High Priority', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  entry.description,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade800),
                ),
              ],
            ),
          ),
          Checkbox(
            value: entry.isCompleted,
            activeColor: AppTheme.primary,
            onChanged: (val) {
              context.read<CalendarBloc>().add(ToggleEntryCompletion(entry.id, val!));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActivityCardItem({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    String? priorityTag,
  }) {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      color: Colors.white.withValues(alpha: 0.88),
      borderColor: Colors.white.withValues(alpha: 0.5),
      child: Row(
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF171D17)),
                    ),
                    if (priorityTag != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: Colors.red.shade700, borderRadius: BorderRadius.circular(4)),
                        child: Text(priorityTag, style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade800),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }

  void _showAddEntryDialog(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    if (authState is! Authenticated) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen()));
      return;
    }

    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    bool isDueDate = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Activity'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
              TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description')),
              SwitchListTile(
                title: const Text('Is Due Date?'),
                value: isDueDate,
                onChanged: (val) => setDialogState(() => isDueDate = val),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                if (titleCtrl.text.isEmpty) return;
                final newEntry = CalendarEntryEntity(
                  id: '',
                  farmId: widget.farmId,
                  title: titleCtrl.text,
                  description: descCtrl.text,
                  date: _selectedDay ?? DateTime.now(),
                  isDueDate: isDueDate,
                );
                context.read<CalendarBloc>().add(AddCalendarEntry(newEntry));

                // Smart Diary Automated Cascades
                final lowerTitle = titleCtrl.text.toLowerCase();
                final baseDate = _selectedDay ?? DateTime.now();

                if (lowerTitle.contains('insemination') || lowerTitle.contains('ai') || lowerTitle.contains('bull service')) {
                  // Gestation logic (approx 283 days)
                  context.read<CalendarBloc>().add(AddCalendarEntry(CalendarEntryEntity(
                    id: '', farmId: widget.farmId, title: 'Dry Off: ${titleCtrl.text}',
                    description: 'Stop milking 60 days before expected calving.',
                    date: baseDate.add(const Duration(days: 223)), isDueDate: true,
                  )));
                  context.read<CalendarBloc>().add(AddCalendarEntry(CalendarEntryEntity(
                    id: '', farmId: widget.farmId, title: 'Calving Prep: ${titleCtrl.text}',
                    description: 'Move to maternity pen, monitor closely.',
                    date: baseDate.add(const Duration(days: 276)), isDueDate: true,
                  )));
                  context.read<CalendarBloc>().add(AddCalendarEntry(CalendarEntryEntity(
                    id: '', farmId: widget.farmId, title: 'Expected Calving: ${titleCtrl.text}',
                    description: 'Expected calving date (283 days post-insemination).',
                    date: baseDate.add(const Duration(days: 283)), isDueDate: true,
                  )));
                } else if (lowerTitle.contains('deworm') || lowerTitle.contains('vaccin')) {
                  // Recurring health check logic (approx 90 days)
                  context.read<CalendarBloc>().add(AddCalendarEntry(CalendarEntryEntity(
                    id: '', farmId: widget.farmId, title: 'Next: ${titleCtrl.text}',
                    description: 'Recurring 90-day health routine.',
                    date: baseDate.add(const Duration(days: 90)), isDueDate: true,
                  )));
                }

                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
