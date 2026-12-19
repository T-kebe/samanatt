import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import '../common/samanatt_brand_logo.dart';

class CagnotteHeroCard extends StatelessWidget {
  final String formattedAmount;
  final int activeTontineCount;

  const CagnotteHeroCard({
    super.key,
    required this.formattedAmount,
    required this.activeTontineCount,
  });

  @override
  Widget build(BuildContext context) {
    final activeLabel =
        '$activeTontineCount tontine${activeTontineCount > 1 ? 's' : ''} '
        'active${activeTontineCount > 1 ? 's' : ''}';

    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingXL),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.tealProfond, AppColors.tealTeranga],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSizes.radiusBanner),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'CAGNOTTE GLOBALE ACTIVE',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.white70,
                    fontSize: AppSizes.fontCaption,
                    fontWeight: FontWeight.w700,
                    letterSpacing: AppSizes.homeHeroLabelLetterSpacing,
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.paddingXS),
              const SamanattBrandLogo(height: 20, lightText: true),
            ],
          ),
          const SizedBox(height: AppSizes.paddingXS),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                formattedAmount,
                style: const TextStyle(
                  color: AppColors.orSoleil,
                  fontSize: AppSizes.fontHeroAmount,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: AppSizes.paddingS),
              const Text(
                'FCFA',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: AppSizes.fontBody,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.paddingM),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.paddingM,
              vertical: AppSizes.paddingS,
            ),
            decoration: BoxDecoration(
              color: AppColors.white14,
              borderRadius: BorderRadius.circular(AppSizes.radiusPill),
            ),
            child: Text(
              activeLabel,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: AppSizes.fontSmall,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
