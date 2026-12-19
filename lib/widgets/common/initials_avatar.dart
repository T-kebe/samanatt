import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';

class InitialsAvatar extends StatelessWidget {
  final String name;
  final bool isDarkMode;
  final double diameter;
  final double fontSize;
  final VoidCallback? onTap;
  final String tooltip;

  const InitialsAvatar({
    super.key,
    required this.name,
    required this.isDarkMode,
    this.diameter = AppSizes.avatarSize,
    this.fontSize = AppSizes.fontBody,
    this.onTap,
    this.tooltip = 'Ouvrir le profil',
  });

  String get _initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final avatar = Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        color: AppColors.avatarBackground,
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.avatarBorder,
          width: AppSizes.avatarBorderWidth,
        ),
      ),
      child: Center(
        child: Text(
          _initials,
          style: TextStyle(
            color: AppColors.avatarText,
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );

    if (onTap == null) return avatar;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusPill),
        child: avatar,
      ),
    );
  }
}
