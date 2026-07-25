import 'dart:io';
import 'package:flutter/material.dart';
import '../../domain/entities/asset_entity.dart';

class AssetAvatarHelper {
  static Map<String, dynamic> getAvatarData(AssetEntity asset) {
    final nameLower = asset.name.toLowerCase();
    final typeLower = asset.type.toLowerCase();
    String emoji = '🌱';
    Color bgStart = Colors.green.shade400;
    Color bgEnd = Colors.green.shade700;

    if (typeLower == 'livestock') {
      emoji = '🐮';
      bgStart = Colors.amber.shade600;
      bgEnd = Colors.orange.shade800;

      if (nameLower.contains('goat') || nameLower.contains('mbuzi')) {
        emoji = '🐐';
        bgStart = Colors.brown.shade400;
        bgEnd = Colors.brown.shade800;
      } else if (nameLower.contains('sheep') || nameLower.contains('kondoo')) {
        emoji = '🐑';
        bgStart = Colors.blueGrey.shade300;
        bgEnd = Colors.blueGrey.shade700;
      } else if (nameLower.contains('chicken') || nameLower.contains('kuku') || nameLower.contains('poultry')) {
        emoji = '🐔';
        bgStart = Colors.red.shade400;
        bgEnd = Colors.orange.shade700;
      } else if (nameLower.contains('pig') || nameLower.contains('nguruwe')) {
        emoji = '🐷';
        bgStart = Colors.pink.shade300;
        bgEnd = Colors.pink.shade600;
      }
    } else {
      // Crops
      emoji = '🌽';
      bgStart = Colors.lightGreen.shade500;
      bgEnd = Colors.green.shade800;

      if (nameLower.contains('coffee') || nameLower.contains('kahawa')) {
        emoji = '☕';
        bgStart = Colors.deepOrange.shade600;
        bgEnd = Colors.brown.shade800;
      } else if (nameLower.contains('tea') || nameLower.contains('chai')) {
        emoji = '🍵';
        bgStart = Colors.teal.shade400;
        bgEnd = Colors.teal.shade800;
      } else if (nameLower.contains('banana') || nameLower.contains('ndizi')) {
        emoji = '🍌';
        bgStart = Colors.amber.shade400;
        bgEnd = Colors.amber.shade700;
      } else if (nameLower.contains('veg') || nameLower.contains('mboga') || nameLower.contains('kale') || nameLower.contains('sukuma')) {
        emoji = '🥬';
        bgStart = const Color(0xFF4CAF50);
        bgEnd = const Color(0xFF1B5E20);
      } else if (nameLower.contains('fruit') || nameLower.contains('tunda') || nameLower.contains('avocado')) {
        emoji = '🥑';
        bgStart = Colors.lime.shade600;
        bgEnd = Colors.green.shade900;
      }
    }

    return {
      'emoji': emoji,
      'bgStart': bgStart,
      'bgEnd': bgEnd,
    };
  }
}

class AssetAvatar extends StatelessWidget {
  final AssetEntity asset;
  final double size;

  const AssetAvatar({
    super.key,
    required this.asset,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    final avatarData = AssetAvatarHelper.getAvatarData(asset);
    final String emoji = avatarData['emoji'];
    final Color bgStart = avatarData['bgStart'];
    final Color bgEnd = avatarData['bgEnd'];

    final bool hasLocalImage = asset.imageUrl != null &&
        asset.imageUrl!.isNotEmpty &&
        File(asset.imageUrl!).existsSync();

    final bool hasNetworkImage = asset.imageUrl != null &&
        asset.imageUrl!.startsWith('http');

    if (hasLocalImage) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipOval(
          child: Image.file(
            File(asset.imageUrl!),
            width: size,
            height: size,
            fit: BoxFit.cover,
          ),
        ),
      );
    } else if (hasNetworkImage) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipOval(
          child: Image.network(
            asset.imageUrl!,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _buildEmojiBadge(size, emoji, bgStart, bgEnd),
          ),
        ),
      );
    }

    return _buildEmojiBadge(size, emoji, bgStart, bgEnd);
  }

  Widget _buildEmojiBadge(double size, String emoji, Color bgStart, Color bgEnd) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [bgStart, bgEnd],
        ),
        boxShadow: [
          BoxShadow(
            color: bgEnd.withValues(alpha: 0.35),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Center(
        child: Text(
          emoji,
          style: TextStyle(fontSize: size * 0.52),
        ),
      ),
    );
  }
}
