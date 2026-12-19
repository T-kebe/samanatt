import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';

class ProfilePreferenceTile extends StatelessWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  const ProfilePreferenceTile({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingM,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
      ),
      tileColor: isDarkMode ? AppColors.darkCard : AppColors.cardLight,
      secondary: Icon(
        isDarkMode ? LucideIcons.moon : LucideIcons.sun,
        color: AppColors.tealTeranga,
        size: AppSizes.iconM,
      ),
      title: Text(isDarkMode ? 'Mode sombre' : 'Mode clair'),
      subtitle: const Text('Adapter l’apparence de l’application'),
      value: isDarkMode,
      activeTrackColor: AppColors.tealTeranga,
      onChanged: onThemeChanged,
    );
  }
}
