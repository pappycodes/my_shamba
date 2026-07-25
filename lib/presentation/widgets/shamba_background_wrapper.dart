import 'dart:io';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class ShambaBackgroundWrapper extends StatelessWidget {
  final Widget child;
  final bool showHeaderGlow;
  final String? customImagePath;

  const ShambaBackgroundWrapper({
    super.key,
    required this.child,
    this.showHeaderGlow = true,
    this.customImagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Responsive Background Image Layer
        Positioned.fill(
          child: _buildBackgroundImage(),
        ),

        // Translucent Atmosphere Overlay for Contrast & Readability
        Positioned.fill(
          child: Container(
            color: Colors.black.withValues(alpha: 0.22),
          ),
        ),

        // Soft Radial Vignette for Sunlit Depth
        if (showHeaderGlow)
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.amber.shade300.withValues(alpha: 0.35),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

        // Foreground App Content
        SafeArea(child: child),
      ],
    );
  }

  Widget _buildBackgroundImage() {
    if (customImagePath != null && File(customImagePath!).existsSync()) {
      return Image.file(
        File(customImagePath!),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        alignment: Alignment.center,
      );
    }

    return Image.asset(
      'assets/shamba_bg.jpg',
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      alignment: Alignment.center,
      errorBuilder: (context, error, stackTrace) {
        // Fallback to organic meadow gradient if asset missing
        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF2E7D32),
                Color(0xFF1B5E20),
                Color(0xFF0F380F),
              ],
            ),
          ),
        );
      },
    );
  }
}
