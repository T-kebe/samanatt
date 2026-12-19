import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';

class ProfileStatsSection extends StatelessWidget {
  final int activeTontineCount;
  final String managedAmount;
  final bool isDarkMode;

  const ProfileStatsSection({
    super.key,
    required this.activeTontineCount,
    required this.managedAmount,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    final primaryText = isDarkMode ? AppColors.white : AppColors.textDark;
    final cardColor = isDarkMode ? AppColors.darkCard : AppColors.authInputBg;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Statistiques rapides',
          style: TextStyle(
            color: primaryText,
            fontSize: AppSizes.fontSubtitle,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: AppSizes.paddingM),
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(AppSizes.paddingM),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(AppSizes.radiusM),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tontines actives',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: AppSizes.fontSmall,
                      ),
                    ),
                    const SizedBox(height: AppSizes.paddingXS),
                    Text(
                      '$activeTontineCount',
                      style: TextStyle(
                        color: primaryText,
                        fontSize: AppSizes.fontTitle,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSizes.paddingM),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(AppSizes.paddingM),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(AppSizes.radiusM),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Cagnotte gérée',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: AppSizes.fontSmall,
                      ),
                    ),
                    const SizedBox(height: AppSizes.paddingXS),
                    Text(
                      '$managedAmount FCFA',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.orSoleil,
                        fontSize: AppSizes.fontBody,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
