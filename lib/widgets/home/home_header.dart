import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import '../common/initials_avatar.dart';

class HomeHeader extends StatelessWidget implements PreferredSizeWidget {
  final String userName;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final VoidCallback onLogout;
  final VoidCallback onProfileTap;

  const HomeHeader({
    super.key,
    required this.userName,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.onLogout,
    required this.onProfileTap,
  });

  @override
  Size get preferredSize => const Size.fromHeight(AppSizes.appBarHeight);

  @override
  Widget build(BuildContext context) {
    final titleColor = isDarkMode ? AppColors.white : AppColors.textDark;

    return AppBar(
      title: Row(
        children: [
          InitialsAvatar(
            name: userName,
            isDarkMode: isDarkMode,
            onTap: onProfileTap,
            tooltip: 'Ouvrir mon profil',
          ),
          const SizedBox(width: AppSizes.paddingM),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bonjour, $userName',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: titleColor,
                    fontSize: AppSizes.fontBody,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Text(
                  'Vos tontines, en toute confiance',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: AppSizes.fontSmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Changer le thème',
          onPressed: onToggleTheme,
          icon: Icon(
            isDarkMode ? LucideIcons.sun : LucideIcons.moon,
            size: AppSizes.iconM,
          ),
        ),
        IconButton(
          tooltip: 'Déconnexion',
          onPressed: onLogout,
          icon: const Icon(LucideIcons.logOut, size: AppSizes.iconM),
        ),
      ],
    );
  }
}
