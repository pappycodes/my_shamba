import 'package:flutter/material.dart';
import '../../core/services/audio_guide_service.dart';
import '../../core/theme/app_theme.dart';
import '../../injection_container.dart';

class AudioGuideButton extends StatefulWidget {
  final String textSwahili;
  final String textEnglish;
  final String? label;

  const AudioGuideButton({
    super.key,
    required this.textSwahili,
    required this.textEnglish,
    this.label,
  });

  @override
  State<AudioGuideButton> createState() => _AudioGuideButtonState();
}

class _AudioGuideButtonState extends State<AudioGuideButton> {
  bool _speaking = false;

  void _toggleSpeak() async {
    final audio = sl<AudioGuideService>();
    setState(() => _speaking = !_speaking);
    await audio.speak(widget.textSwahili, widget.textEnglish);
    if (mounted) {
      setState(() => _speaking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _toggleSpeak,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: _speaking ? AppTheme.primary : AppTheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _speaking ? AppTheme.primary : AppTheme.primary.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _speaking ? Icons.volume_up : Icons.campaign_rounded,
              size: 18,
              color: _speaking ? Colors.white : AppTheme.primary,
            ),
            if (widget.label != null) ...[
              const SizedBox(width: 4),
              Text(
                widget.label!,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: _speaking ? Colors.white : AppTheme.primary,
                ),
              ),
            ] else ...[
              const SizedBox(width: 4),
              Text(
                _speaking ? 'Inasoma...' : 'Sikia',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: _speaking ? Colors.white : AppTheme.primary,
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
