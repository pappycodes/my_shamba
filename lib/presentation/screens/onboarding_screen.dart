import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/main_navigation_shell.dart';
import '../widgets/shamba_background_wrapper.dart';
import 'farm_setup_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  String? _savedWard;
  bool _isCheckingPrefs = true;
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    _checkSavedLocation();
  }

  Future<void> _checkSavedLocation() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _savedWard = prefs.getString('saved_ward');
        _isCheckingPrefs = false;
      });
    }
  }

  void _navigateToNextScreen() async {
    if (_isNavigating) return;
    setState(() => _isNavigating = true);

    await Future.delayed(const Duration(milliseconds: 60));

    final Widget targetScreen = (_savedWard == null || _savedWard!.isEmpty)
        ? const FarmSetupScreen(ownerId: 'guest')
        : const MainNavigationShell(farmId: 'guest');

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => targetScreen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final fade = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
          final scale = Tween<double>(begin: 0.92, end: 1.0).animate(fade);
          return FadeTransition(
            opacity: fade,
            child: ScaleTransition(
              scale: scale,
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF5),
      body: ShambaBackgroundWrapper(
        child: SafeArea(
          child: Column(
            children: [
              // Header Shell
              _buildHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Column(
                    children: [
                      const SizedBox(height: 12),
                      // Growth Powered By Tech Badge
                      _buildGrowthBadge(),
                      const SizedBox(height: 16),
                      // Main Headline & Subtitle
                      _buildHeroTitle(),
                      const SizedBox(height: 24),
                      // Get Started & Log In Action Buttons
                      _buildActionButtons(),
                      const SizedBox(height: 24),
                      // Social Proof Avatar Trust Row
                      _buildSocialProof(),
                      const SizedBox(height: 28),
                      // Glassmorphic Farm Visual Card with Floating Widgets
                      _buildHeroGlassCard(),
                      const SizedBox(height: 32),
                      // Stats Sovereignty Bar
                      _buildStatsBar(),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.15))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: const [
              Icon(Icons.agriculture_rounded, color: Color(0xFFFCAB28), size: 28),
              SizedBox(width: 8),
              Text(
                'My Shamba',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 6, offset: Offset(0, 2))],
                ),
              ),
            ],
          ),
          ElevatedButton(
            onPressed: (_isCheckingPrefs || _isNavigating) ? null : _navigateToNextScreen,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFCAB28),
              foregroundColor: const Color(0xFF2A1800),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            ),
            child: const Text('Get Started', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          ),
        ],
      ),
    );
  }

  Widget _buildGrowthBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.eco_rounded, color: AppTheme.primary, size: 16),
          SizedBox(width: 6),
          Text(
            'GROWTH POWERED BY TECH',
            style: TextStyle(
              color: AppTheme.primary,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroTitle() {
    return Column(
      children: [
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              height: 1.15,
              shadows: [Shadow(color: Colors.black87, blurRadius: 10, offset: Offset(0, 3))],
            ),
            children: [
              TextSpan(text: 'Your Digital '),
              TextSpan(
                text: 'Shamba',
                style: TextStyle(
                  color: Color(0xFFFCAB28),
                  fontStyle: FontStyle.italic,
                ),
              ),
              TextSpan(text: ' Awaits'),
            ],
          ),
        ),
        SizedBox(height: 12),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.0),
          child: Text(
            'Cultivate growth and manage your farm with ease. From crop tracking to soil health, take your agriculture to the next level with precision tools.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: Colors.white,
              height: 1.45,
              fontWeight: FontWeight.w500,
              shadows: [Shadow(color: Colors.black87, blurRadius: 6, offset: Offset(0, 2))],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return ElevatedButton(
      onPressed: (_isCheckingPrefs || _isNavigating) ? null : _navigateToNextScreen,
      style: ElevatedButton.styleFrom(
        elevation: 4,
        backgroundColor: const Color(0xFFFCAB28),
        foregroundColor: const Color(0xFF2A1800),
        minimumSize: const Size(double.infinity, 54),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(28)),
        ),
      ),
      child: _isNavigating
          ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2A1800)),
                  ),
                ),
                SizedBox(width: 12),
                Text(
                  "🌱 Opening My Shamba...",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2A1800)),
                ),
              ],
            )
          : const Text("Get Started", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildSocialProof() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 84,
          height: 36,
          child: Stack(
            children: [
              _buildAvatarCircle('🐮', const Color(0xFF4CAF50), 0),
              _buildAvatarCircle('🌽', const Color(0xFFFF9800), 22),
              _buildAvatarCircle('🐔', const Color(0xFF2196F3), 44),
            ],
          ),
        ),
        const SizedBox(width: 10),
        RichText(
          text: const TextSpan(
            style: TextStyle(
              fontSize: 13,
              color: Colors.white,
              fontWeight: FontWeight.w600,
              shadows: [Shadow(color: Colors.black87, blurRadius: 6, offset: Offset(0, 2))],
            ),
            children: [
              TextSpan(text: 'Trusted by '),
              TextSpan(text: '2,000+ ', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFCAB28))),
              TextSpan(text: 'farmers'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAvatarCircle(String emoji, Color bg, double leftOffset) {
    return Positioned(
      left: leftOffset,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: bg.withValues(alpha: 0.15),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Center(
          child: Text(emoji, style: const TextStyle(fontSize: 16)),
        ),
      ),
    );
  }

  Widget _buildHeroGlassCard() {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      color: Colors.white.withValues(alpha: 0.8),
      borderColor: AppTheme.primary.withValues(alpha: 0.25),
      child: Column(
        children: [
          Container(
            height: 190,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF2E7D32),
                  const Color(0xFF1B5E20),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Stack(
              children: [
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.nature_people_rounded, size: 64, color: Colors.white),
                      SizedBox(height: 8),
                      Text(
                        'My Shamba Smart Farm',
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                // Floating Widget 1: Humidity
                Positioned(
                  top: 12,
                  left: 12,
                  child: GlassCard(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    color: Colors.white.withValues(alpha: 0.85),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.wb_sunny_rounded, color: Colors.orange, size: 18),
                        SizedBox(width: 6),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Optimal Growth', style: TextStyle(fontSize: 9, color: AppTheme.textSecondary, fontWeight: FontWeight.bold)),
                            Text('94% Humidity', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.primary)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                // Floating Widget 2: Crop Yield
                Positioned(
                  bottom: 12,
                  right: 12,
                  child: GlassCard(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    color: Colors.white.withValues(alpha: 0.85),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Text('Crop Yield ', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                            Text('+12%', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primary)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        SizedBox(
                          width: 90,
                          height: 5,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: 0.75,
                              backgroundColor: Colors.grey.shade200,
                              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primary),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsBar() {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('50k+', 'Acres Managed'),
          _buildStatDivider(),
          _buildStatItem('15+', 'Crop Varieties'),
          _buildStatDivider(),
          _buildStatItem('24/7', 'Soil Monitoring'),
          _buildStatDivider(),
          _buildStatItem('100%', 'Digital Sovereignty'),
        ],
      ),
    );
  }

  Widget _buildStatItem(String number, String label) {
    return Column(
      children: [
        Text(
          number,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: AppTheme.primary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 9,
            color: Color(0xFF42493E),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildStatDivider() {
    return Container(
      height: 28,
      width: 1,
      color: Colors.grey.shade300,
    );
  }
}
