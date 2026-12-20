import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../models/tontine.dart';
import '../../providers/tontine_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';

class TontineRythmeBanner extends StatelessWidget {
  final Tontine tontine;
  final bool isDarkMode;

  const TontineRythmeBanner({
    super.key,
    required this.tontine,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    final seances = tontine.nombreSeancesParTourEffectif;
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : AppColors.neutralBg,
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
        border: Border.all(
          color: isDarkMode ? AppColors.white12 : AppColors.borderLight,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSizes.paddingS),
            decoration: BoxDecoration(
              color: AppColors.orSoleilBg,
              borderRadius: BorderRadius.circular(AppSizes.radiusM),
            ),
            child: const Icon(
              LucideIcons.calendarClock,
              size: AppSizes.iconM,
              color: AppColors.orSoleil,
            ),
          ),
          const SizedBox(width: AppSizes.paddingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Rythme des cotisations',
                  style: TextStyle(
                    fontSize: AppSizes.fontBody,
                    fontWeight: FontWeight.w800,
                    color: isDarkMode ? AppColors.white : AppColors.textDark,
                  ),
                ),
                const SizedBox(height: AppSizes.paddingXS),
                Text(
                  TontineProvider.libelleRythme(tontine),
                  style: TextStyle(
                    fontSize: AppSizes.fontSmall,
                    fontWeight: FontWeight.w600,
                    color: isDarkMode ? AppColors.white70 : AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: AppSizes.paddingXS),
                Text(
                  seances > 1
                      ? '1 tour = $seances cotisations par membre'
                      : '1 tour = 1 cotisation par membre',
                  style: TextStyle(
                    fontSize: AppSizes.fontSmall,
                    color: isDarkMode ? AppColors.white70 : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
