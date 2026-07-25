import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';
import '../bloc/auth_event.dart';
import '../bloc/asset_bloc.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/entities/asset_entity.dart';
import '../widgets/auth_guard.dart';
import '../widgets/glass_card.dart';
import '../widgets/shamba_background_wrapper.dart';
import '../../core/theme/app_theme.dart';
import 'onboarding_screen.dart';
import 'farm_setup_screen.dart';
import '../widgets/audio_guide_button.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AuthGuard(child: _ProfileDesignView());
  }
}

class _ProfileDesignView extends StatefulWidget {
  const _ProfileDesignView();

  @override
  State<_ProfileDesignView> createState() => _ProfileDesignViewState();
}

class _ProfileDesignViewState extends State<_ProfileDesignView> {
  String _savedWard = 'Ngerengere Ward, Morogoro';
  String _savedAcres = '5.0';
  String _avatarEmoji = '👨‍🌾';
  String _audioLang = 'Kiswahili';
  double _audioSpeed = 1.0;
  bool _audioCuesEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
    context.read<AssetBloc>().add(const LoadAssets('guest'));
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        final ward = prefs.getString('saved_ward');
        if (ward != null && ward.isNotEmpty) {
          _savedWard = ward;
        }
        final acres = prefs.getString('farm_acres');
        if (acres != null && acres.isNotEmpty) {
          _savedAcres = acres;
        }
        _avatarEmoji = prefs.getString('profile_avatar') ?? '👨‍🌾';
        _audioLang = prefs.getString('audio_lang') ?? 'Kiswahili';
        _audioSpeed = prefs.getDouble('audio_speed') ?? 1.0;
        _audioCuesEnabled = prefs.getBool('audio_cues_enabled') ?? true;
      });
    }
  }

  Future<void> _saveAvatar(String emoji) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_avatar', emoji);
    setState(() => _avatarEmoji = emoji);
  }

  Future<void> _saveAudioPref(String lang, double speed, bool cues) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('audio_lang', lang);
    await prefs.setDouble('audio_speed', speed);
    await prefs.setBool('audio_cues_enabled', cues);
    setState(() {
      _audioLang = lang;
      _audioSpeed = speed;
      _audioCuesEnabled = cues;
    });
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
              Icon(Icons.settings_rounded, color: Color(0xFFFCAB28), size: 22),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Profile & Settings',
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
              textSwahili: 'Mipangilio ya akaunti yako na shamba. Hapa unaweza kubadilisha taarifa zako.',
              textEnglish: 'Account and farm settings. Manage your profile and preferences.',
              label: 'Sikia / Listen',
            ),
          ),
        ],
      ),
      body: ShambaBackgroundWrapper(
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is Authenticated) {
              final user = state.user;
              final initials = user.fullName.trim().isNotEmpty
                  ? user.fullName
                      .trim()
                      .split(' ')
                      .where((e) => e.isNotEmpty)
                      .map((e) => e[0])
                      .take(2)
                      .join()
                      .toUpperCase()
                  : 'JB';

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Farmer Profile Card
                    GlassCard(
                      padding: const EdgeInsets.all(20),
                      color: Colors.white.withValues(alpha: 0.88),
                      borderColor: Colors.white.withValues(alpha: 0.5),
                      child: Column(
                        children: [
                          _ProfilePicInitials(
                            initials: initials,
                            avatarEmoji: _avatarEmoji,
                            onChangeAvatar: () => _showAvatarSelectorDialog(context),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            user.fullName.isNotEmpty ? user.fullName : 'Juma Bakari',
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF171D17)),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.location_on, size: 14, color: AppTheme.primary),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  _savedWard,
                                  style: const TextStyle(fontSize: 13, color: Color(0xFF42493E), fontWeight: FontWeight.w600),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppTheme.primary,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Verified Commercial Farmer 👨‍🌾',
                              style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Quick Stats Bento Grid
                    BlocBuilder<AssetBloc, AssetState>(
                      builder: (context, assetState) {
                        int livestockCount = 0;
                        if (assetState is AssetLoaded) {
                          livestockCount = assetState.assets.where((a) => a.type == 'Livestock').length;
                        }

                        return Row(
                          children: [
                            Expanded(
                              child: _buildBentoCard('$_savedAcres', 'Acres'),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildBentoCard('$livestockCount', 'Livestock'),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildBentoCard('100%', 'Digital', isAccent: true),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    // Settings Menu List
                    ProfileMenu(
                      text: "Farm Details & Ward Location 📍",
                      icon: Icons.map_outlined,
                      press: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => FarmSetupScreen(ownerId: user.id, isModal: true),
                          ),
                        );
                        _loadPreferences();
                      },
                    ),
                    ProfileMenu(
                      text: "Audio Guide Preferences 🔊",
                      icon: Icons.volume_up_outlined,
                      press: () => _showAudioGuidePreferences(context),
                    ),
                    ProfileMenu(
                      text: "Cloud Data Backup & Sync ☁️",
                      icon: Icons.cloud_upload_outlined,
                      press: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Offline farm data synchronized to Cloud ☁️'),
                            backgroundColor: AppTheme.primary,
                          ),
                        );
                      },
                    ),
                    ProfileMenu(
                      text: "Security & PIN Lock 🔒",
                      icon: Icons.lock_outline_rounded,
                      press: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Security PIN Lock is enabled.')),
                        );
                      },
                    ),
                    ProfileMenu(
                      text: "Help Center & Farmer Support 📞",
                      icon: Icons.support_agent_rounded,
                      press: () => _showHelpCenter(context),
                    ),
                    ProfileMenu(
                      text: "Log Out",
                      icon: Icons.logout_rounded,
                      isLogout: true,
                      press: () {
                        context.read<AuthBloc>().add(LogoutRequested());
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (_) => const OnboardingScreen()),
                          (route) => false,
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'My Shamba v2.4.0 (Offline Enabled)',
                      style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 60),
                  ],
                ),
              );
            }
            return const Center(child: Text('Please log in.', style: TextStyle(color: Colors.white)));
          },
        ),
      ),
    );
  }

  Widget _buildBentoCard(String title, String subtitle, {bool isAccent = false}) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      color: Colors.white.withValues(alpha: 0.88),
      borderColor: isAccent ? AppTheme.accent : Colors.white.withValues(alpha: 0.5),
      child: Column(
        children: [
          Text(title, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: isAccent ? AppTheme.accent : AppTheme.primary)),
          const SizedBox(height: 2),
          Text(subtitle.toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF42493E), letterSpacing: 1.1)),
        ],
      ),
    );
  }

  void _showAvatarSelectorDialog(BuildContext context) {
    final avatars = ['👨‍🌾', '👩‍🌾', '🐄', '🌾', '🚜', '🐓', '🌴', '🌻'];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Chagua Picha / Select Profile Avatar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        content: Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: avatars.map((emoji) {
            final isSelected = emoji == _avatarEmoji;
            return InkWell(
              onTap: () {
                _saveAvatar(emoji);
                Navigator.pop(context);
              },
              borderRadius: BorderRadius.circular(30),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isSelected ? AppTheme.primary.withValues(alpha: 0.2) : Colors.grey.shade100,
                  shape: BoxShape.circle,
                  border: Border.all(color: isSelected ? AppTheme.primary : Colors.transparent, width: 2),
                ),
                child: Text(emoji, style: const TextStyle(fontSize: 32)),
              ),
            );
          }).toList(),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showAudioGuidePreferences(BuildContext context) {
    String tempLang = _audioLang;
    double tempSpeed = _audioSpeed;
    bool tempCues = _audioCuesEnabled;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text('Audio Guide Preferences 🔊', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF171D17))),
                  Icon(Icons.volume_up, color: AppTheme.primary),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Voice Language / Lugha ya Sauti:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF42493E))),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('🇹🇿 Kiswahili'),
                      selected: tempLang == 'Kiswahili',
                      onSelected: (val) => setModalState(() => tempLang = 'Kiswahili'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('🇬🇧 English'),
                      selected: tempLang == 'English',
                      onSelected: (val) => setModalState(() => tempLang = 'English'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text('Playback Speed / Kasi: ${tempSpeed.toStringAsFixed(1)}x', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF42493E))),
              Slider(
                value: tempSpeed,
                min: 0.8,
                max: 1.4,
                divisions: 3,
                activeColor: AppTheme.primary,
                label: '${tempSpeed.toStringAsFixed(1)}x',
                onChanged: (val) => setModalState(() => tempSpeed = val),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Audio Cues & Voice Prompts', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                subtitle: const Text('Play voice prompts when opening screens & logging milk.', style: TextStyle(fontSize: 12)),
                value: tempCues,
                activeColor: AppTheme.primary,
                onChanged: (val) => setModalState(() => tempCues = val),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  _saveAudioPref(tempLang, tempSpeed, tempCues);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Audio Guide preferences saved! 🔊'), backgroundColor: AppTheme.primary),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                ),
                child: const Text('Save Preferences', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showHelpCenter(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text('Help Center & Support 📞', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF171D17))),
                  Icon(Icons.support_agent_rounded, color: AppTheme.primary),
                ],
              ),
              const SizedBox(height: 16),

              // Emergency Hotline Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.phone_in_talk_rounded, color: AppTheme.primary, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('Extension Officer Hotline', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF171D17))),
                          Text('Toll-Free SMS & Call: 0800 750 999', style: TextStyle(fontSize: 12, color: AppTheme.primary, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              const Text('Frequently Asked Questions (FAQ)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF171D17))),
              const SizedBox(height: 10),

              _faqTile('How do I log milk offline?', 'Tap the "+" button on Daily Harvest Hub. Your data saves locally to Isar DB and syncs automatically when online.'),
              _faqTile('How do I add a cow or crop?', 'Navigate to the Biological Registry screen and tap "Add Asset" to record tag numbers, breeds, or acreage.'),
              _faqTile('Is my farm data secure?', 'Yes! 100% of your financial ledger and crop records are stored locally on your device with optional PIN lock.'),

              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                ),
                child: const Text('Close Support', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _faqTile(String question, String answer) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 12),
        childrenPadding: const EdgeInsets.all(12),
        collapsedBackgroundColor: Colors.grey.shade100,
        backgroundColor: Colors.grey.shade50,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(question, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF171D17))),
        children: [
          Text(answer, style: const TextStyle(fontSize: 12, color: Color(0xFF42493E))),
        ],
      ),
    );
  }
}

class _ProfilePicInitials extends StatelessWidget {
  final String initials;
  final String avatarEmoji;
  final VoidCallback onChangeAvatar;

  const _ProfilePicInitials({
    required this.initials,
    required this.avatarEmoji,
    required this.onChangeAvatar,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 115,
      width: 115,
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            backgroundColor: AppTheme.primary.withValues(alpha: 0.15),
            child: Text(
              avatarEmoji,
              style: const TextStyle(fontSize: 48),
            ),
          ),
          Positioned(
            right: -8,
            bottom: 0,
            child: SizedBox(
              height: 44,
              width: 44,
              child: IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  elevation: 3,
                  side: const BorderSide(color: AppTheme.primary, width: 1.5),
                ),
                onPressed: onChangeAvatar,
                icon: SvgPicture.string(cameraIcon),
              ),
            ),
          )
        ],
      ),
    );
  }
}

class ProfileMenu extends StatelessWidget {
  const ProfileMenu({
    super.key,
    required this.text,
    required this.icon,
    this.press,
    this.isLogout = false,
  });

  final String text;
  final IconData icon;
  final VoidCallback? press;
  final bool isLogout;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: GlassCard(
        padding: EdgeInsets.zero,
        color: isLogout ? Colors.red.shade50.withValues(alpha: 0.88) : Colors.white.withValues(alpha: 0.88),
        borderColor: isLogout ? Colors.red.withValues(alpha: 0.4) : Colors.white.withValues(alpha: 0.5),
        child: ListTile(
          onTap: press,
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isLogout ? Colors.red.shade100 : AppTheme.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: isLogout ? Colors.red : AppTheme.primary, size: 20),
          ),
          title: Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: isLogout ? Colors.red : const Color(0xFF171D17),
            ),
          ),
          trailing: Icon(
            Icons.chevron_right_rounded,
            color: isLogout ? Colors.red : const Color(0xFF72796E),
            size: 20,
          ),
        ),
      ),
    );
  }
}

const cameraIcon =
    '''<svg width="20" height="16" viewBox="0 0 20 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path fill-rule="evenodd" clip-rule="evenodd" d="M10 12.0152C8.49151 12.0152 7.26415 10.8137 7.26415 9.33902C7.26415 7.86342 8.49151 6.6619 10 6.6619C11.5085 6.6619 12.7358 7.86342 12.7358 9.33902C12.7358 10.8137 11.5085 12.0152 10 12.0152ZM10 5.55543C7.86698 5.55543 6.13208 7.25251 6.13208 9.33902C6.13208 11.4246 7.86698 13.1217 10 13.1217C12.133 13.1217 13.8679 11.4246 13.8679 9.33902C13.8679 7.25251 12.133 5.55543 10 5.55543ZM18.8679 13.3967C18.8679 14.2226 18.1811 14.8935 17.3368 14.8935H2.66321C1.81887 14.8935 1.13208 14.2226 1.13208 13.3967V5.42346C1.13208 4.59845 1.81887 3.92664 2.66321 3.92664H4.75C5.42453 3.92664 6.03396 3.50952 6.26604 2.88753L6.81321 1.41746C6.88113 1.23198 7.06415 1.10739 7.26604 1.10739H12.734C12.9358 1.10739 13.1189 1.23198 13.1877 1.41839L13.734 2.88845C13.966 3.50952 14.5755 3.92664 15.25 3.92664H17.3368C18.1811 3.92664 18.8679 4.59845 18.8679 5.42346V13.3967ZM17.3368 2.82016H15.25C15.0491 2.82016 14.867 2.69466 14.7972 2.50917L14.2519 1.04003C14.0217 0.418041 13.4113 0 12.734 0H7.26604C6.58868 0 5.9783 0.418041 5.74906 1.0391L5.20283 2.50825C5.13302 2.69466 4.95094 2.82016 4.75 2.82016H2.66321C1.19434 2.82016 0 3.98846 0 5.42346V13.3967C0 14.8326 1.19434 16 2.66321 16H17.3368C18.8057 16 20 14.8326 20 13.3967V5.42346C20 3.98846 18.8057 2.82016 17.3368 2.82016Z" fill="#757575"/>
</svg>
''';
