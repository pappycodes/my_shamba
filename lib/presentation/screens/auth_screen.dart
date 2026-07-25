import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../../core/theme/app_theme.dart';
import '../screens/farm_setup_screen.dart';
import '../widgets/glass_card.dart';
import '../widgets/main_navigation_shell.dart';
import '../widgets/shamba_background_wrapper.dart';
import '../../domain/repositories/farm_repository.dart';
import '../../injection_container.dart';

class AuthScreen extends StatefulWidget {
  final bool initialIsLogin;
  const AuthScreen({super.key, this.initialIsLogin = false});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  late bool _isLogin;
  bool _obscurePassword = true;
  bool _agreeTerms = true;

  @override
  void initState() {
    super.initState();
    _isLogin = widget.initialIsLogin;
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF5),
      body: ShambaBackgroundWrapper(
        child: SafeArea(
          child: BlocListener<AuthBloc, AuthState>(
            listener: (context, state) async {
              if (state is AuthError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.red,
                  ),
                );
              } else if (state is Authenticated) {
                final farmRepo = sl<FarmRepository>();
                final farmResult = await farmRepo.getFarm(state.user.id);

                if (mounted) {
                  farmResult.fold(
                    (failure) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FarmSetupScreen(ownerId: state.user.id),
                        ),
                      );
                    },
                    (farm) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MainNavigationShell(farmId: farm.id),
                        ),
                      );
                    },
                  );
                }
              }
            },
            child: Column(
              children: [
                // Top Navigation Anchor
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 480),
                        child: GlassCard(
                          padding: const EdgeInsets.all(24),
                          color: Colors.white.withValues(alpha: 0.9),
                          borderColor: AppTheme.primary.withValues(alpha: 0.2),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Title & Subtitle
                              Text(
                                _isLogin ? "Welcome Back" : "Cultivate Your Growth",
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF191C1A),
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _isLogin
                                    ? "Sign in with your email and password to manage your shamba."
                                    : "Join a community of digital farmers and start managing your land with precision.",
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF42493E),
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 24),

                              // Dynamic Form Fields
                              _buildForm(),

                              const SizedBox(height: 24),

                              // Bento Style Divider
                              Row(
                                children: const [
                                  Expanded(child: Divider(color: Color(0xFFC2C9BB))),
                                  Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 12),
                                    child: Text(
                                      'OR CONTINUE WITH',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF72796E),
                                        letterSpacing: 1.0,
                                      ),
                                    ),
                                  ),
                                  Expanded(child: Divider(color: Color(0xFFC2C9BB))),
                                ],
                              ),
                              const SizedBox(height: 20),

                              // Social Provider Buttons
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildSocialButton(
                                      icon: Icons.g_mobiledata_rounded,
                                      label: 'Google',
                                      onTap: () {},
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildSocialButton(
                                      icon: Icons.apple,
                                      label: 'Apple',
                                      onTap: () {},
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 24),

                              // Toggle Login / Sign Up Mode
                              Center(
                                child: GestureDetector(
                                  onTap: () => setState(() => _isLogin = !_isLogin),
                                  child: RichText(
                                    text: TextSpan(
                                      style: const TextStyle(fontSize: 14, color: Color(0xFF42493E)),
                                      children: [
                                        TextSpan(
                                          text: _isLogin
                                              ? "Don't have an account? "
                                              : "Already have an account? ",
                                        ),
                                        TextSpan(
                                          text: _isLogin ? "Sign up" : "Log in",
                                          style: const TextStyle(
                                            color: AppTheme.primary,
                                            fontWeight: FontWeight.bold,
                                            decoration: TextDecoration.underline,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.75),
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: const [
              Icon(Icons.agriculture_rounded, color: AppTheme.primary, size: 28),
              SizedBox(width: 8),
              Text(
                'My Shamba',
                style: TextStyle(
                  color: AppTheme.primary,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.close_rounded, color: Color(0xFF42493E)),
            onPressed: () => Navigator.maybePop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!_isLogin) ...[
          // First Name
          _buildInputField(
            label: "First Name",
            hint: "John",
            controller: _firstNameCtrl,
            icon: Icons.person_outline_rounded,
          ),
          const SizedBox(height: 16),
          // Last Name
          _buildInputField(
            label: "Last Name",
            hint: "Doe",
            controller: _lastNameCtrl,
            icon: Icons.person_outline_rounded,
          ),
          const SizedBox(height: 16),
          // Phone Number
          _buildInputField(
            label: "Phone Number",
            hint: "+254 700 000000",
            controller: _phoneCtrl,
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 16),
        ],
        // Email Address
        _buildInputField(
          label: "Email Address",
          hint: "john@myshamba.com",
          controller: _emailCtrl,
          icon: Icons.mail_outline_rounded,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 16),
        // Password Field
        _buildInputField(
          label: "Password",
          hint: "••••••••",
          controller: _passCtrl,
          icon: Icons.lock_outline_rounded,
          obscureText: _obscurePassword,
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
              color: const Color(0xFF72796E),
              size: 20,
            ),
            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
          ),
        ),
        if (!_isLogin) ...[
          const SizedBox(height: 14),
          // Terms & Conditions Checkbox
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                height: 24,
                width: 24,
                child: Checkbox(
                  value: _agreeTerms,
                  activeColor: AppTheme.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  onChanged: (val) => setState(() => _agreeTerms = val ?? true),
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  "I agree to the Terms and Conditions and Privacy Policy.",
                  style: TextStyle(fontSize: 12, color: Color(0xFF42493E)),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 24),
        // Submit Button
        BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is AuthLoading) {
              return Container(
                height: 52,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                ),
              );
            }
            return ElevatedButton(
              onPressed: (_agreeTerms || _isLogin) ? _onAction : null,
              style: ElevatedButton.styleFrom(
                elevation: 3,
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                shadowColor: AppTheme.primary.withValues(alpha: 0.35),
              ),
              child: Text(
                _isLogin ? "Sign In" : "Create Account",
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildInputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    Widget? suffixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Color(0xFF191C1A),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFEDF1EB),
            borderRadius: BorderRadius.circular(14),
          ),
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            style: const TextStyle(fontSize: 15, color: Color(0xFF191C1A)),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: Color(0xFF72796E), fontSize: 14),
              prefixIcon: Icon(icon, color: const Color(0xFF72796E), size: 20),
              suffixIcon: suffixIcon,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSocialButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFC2C9BB)),
          borderRadius: BorderRadius.circular(14),
          color: Colors.white.withValues(alpha: 0.8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFF191C1A), size: 22),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Color(0xFF191C1A),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onAction() {
    if (_isLogin) {
      context
          .read<AuthBloc>()
          .add(LoginRequested(_emailCtrl.text, _passCtrl.text));
    } else {
      context.read<AuthBloc>().add(SignUpRequested(
            email: _emailCtrl.text,
            password: _passCtrl.text,
            fullName: "${_firstNameCtrl.text} ${_lastNameCtrl.text}",
            phoneNumber: _phoneCtrl.text,
          ));
    }
  }
}
