import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';
import '../widgets/auth_guard.dart';
import '../screens/harvest_hub_screen.dart';
import '../screens/registry_screen.dart';
import '../screens/ledger_screen.dart';
import '../screens/workshop_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/products_screen.dart';
import '../screens/calendar_screen.dart';
import '../screens/analytics_simulator_screen.dart';
import '../../core/theme/app_theme.dart';

class MainNavigationShell extends StatefulWidget {
  final String farmId;
  const MainNavigationShell({super.key, required this.farmId});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _currentIndex = 0;
  late TutorialCoachMark tutorialCoachMark;

  final GlobalKey _hubKey = GlobalKey();
  final GlobalKey _registryKey = GlobalKey();
  final GlobalKey _ledgerKey = GlobalKey();

  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      HarvestHubScreen(farmId: widget.farmId),
      CalendarScreen(farmId: widget.farmId),
      RegistryScreen(farmId: widget.farmId),
      AuthGuard(child: LedgerScreen(farmId: widget.farmId)),
      const ProfileScreen(),
    ];
    _checkFirstTimeTour();
  }

  Future<void> _checkFirstTimeTour() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeenTour = prefs.getBool('has_seen_tour') ?? false;

    if (!hasSeenTour) {
      Future.delayed(const Duration(milliseconds: 500), () {
        _showTour();
        prefs.setBool('has_seen_tour', true);
      });
    }
  }

  void _showTour() {
    tutorialCoachMark = TutorialCoachMark(
      targets: _createTargets(),
      colorShadow: AppTheme.primary,
      textSkip: "SKIP",
      paddingFocus: 10,
      opacityShadow: 0.8,
    )..show(context: context);
  }

  List<TargetFocus> _createTargets() {
    return [
      TargetFocus(
        identify: "HubTarget",
        keyTarget: _hubKey,
        alignSkip: Alignment.topRight,
        contents: [
          TargetContent(
            align: ContentAlign.top,
            builder: (context, controller) {
              return const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Daily Harvest Hub", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
                  SizedBox(height: 10),
                  Text("Log your daily milk and eggs here, and keep your streak alive!", style: TextStyle(color: Colors.white)),
                ],
              );
            },
          ),
        ],
      ),
      TargetFocus(
        identify: "RegistryTarget",
        keyTarget: _registryKey,
        alignSkip: Alignment.topRight,
        contents: [
          TargetContent(
            align: ContentAlign.top,
            builder: (context, controller) {
              return const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Biological Registry", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
                  SizedBox(height: 10),
                  Text("Track your livestock dossiers and crop blocks here.", style: TextStyle(color: Colors.white)),
                ],
              );
            },
          ),
        ],
      ),
      TargetFocus(
        identify: "LedgerTarget",
        keyTarget: _ledgerKey,
        alignSkip: Alignment.topRight,
        contents: [
          TargetContent(
            align: ContentAlign.top,
            builder: (context, controller) {
              return const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Cash Ledger", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
                  SizedBox(height: 10),
                  Text("Track income and expenses. This is protected and requires you to log in!", style: TextStyle(color: Colors.white)),
                ],
              );
            },
          ),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _buildDrawer(),
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withValues(alpha: 0.18),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            selectedItemColor: AppTheme.primary,
            unselectedItemColor: AppTheme.textSecondary,
            selectedFontSize: 12,
            unselectedFontSize: 11,
            elevation: 0,
            items: [
              BottomNavigationBarItem(
                icon: Container(key: _hubKey, child: const Icon(Icons.home_rounded)),
                activeIcon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.home_rounded, color: AppTheme.primary),
                ),
                label: 'Hub',
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.calendar_month_rounded),
                activeIcon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.calendar_month_rounded, color: AppTheme.primary),
                ),
                label: 'Calendar',
              ),
              BottomNavigationBarItem(
                icon: Container(key: _registryKey, child: const Icon(Icons.pets_rounded)),
                activeIcon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.pets_rounded, color: AppTheme.primary),
                ),
                label: 'Registry',
              ),
              BottomNavigationBarItem(
                icon: Container(key: _ledgerKey, child: const Icon(Icons.account_balance_wallet_rounded)),
                activeIcon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.account_balance_wallet_rounded, color: AppTheme.primary),
                ),
                label: 'Finance',
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.person_rounded),
                activeIcon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person_rounded, color: AppTheme.primary),
                ),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 60, bottom: 24, left: 20, right: 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Image.asset('assets/logo.png', height: 48, width: 48),
                ),
                const SizedBox(height: 14),
                const Text(
                  'My Shamba 🌾',
                  style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Shamba Langu Limehifadhiwa',
                    style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(10)),
                    child: Icon(Icons.analytics_rounded, color: Colors.blue.shade700),
                  ),
                  title: const Text('Simulators & Analytics', style: TextStyle(fontWeight: FontWeight.bold)),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const AnalyticsSimulatorScreen()));
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(10)),
                    child: Icon(Icons.agriculture_rounded, color: Colors.green.shade700),
                  ),
                  title: const Text('Farm Products', style: TextStyle(fontWeight: FontWeight.bold)),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => ProductsScreen(farmId: widget.farmId)));
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(10)),
                    child: Icon(Icons.build_rounded, color: Colors.amber.shade800),
                  ),
                  title: const Text('Workshop & Tools', style: TextStyle(fontWeight: FontWeight.bold)),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => WorkshopScreen(farmId: widget.farmId)));
                  },
                ),
                const Divider(indent: 16, endIndent: 16),
                const AboutListTile(
                  icon: Icon(Icons.info_outline_rounded),
                  applicationName: 'My Shamba',
                  applicationVersion: '1.0.0',
                  aboutBoxChildren: [Text('Empowering farmers with precision data.')],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
