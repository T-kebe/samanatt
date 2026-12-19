import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';

class AuthIntro extends StatelessWidget {
  final String title;
  final String subtitle;

  const AuthIntro({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: AppSizes.fontHeroAmount,
            fontWeight: FontWeight.w800,
            color: isDark ? AppColors.white : AppColors.textDark,
          ),
        ),
        const SizedBox(height: AppSizes.paddingXS),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: AppSizes.fontBody,
            color: isDark ? AppColors.white70 : AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}
