import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../providers/tontine_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';

class RythmeRecapCard extends StatelessWidget {
  final String frequenceCotisation;
  final String? jourCotisation;
  final int nombreSeancesParTour;
  final double montantCotisation;
  final int nombreMembres;
  final bool isDarkMode;

  const RythmeRecapCard({
    super.key,
    required this.frequenceCotisation,
    required this.jourCotisation,
    required this.nombreSeancesParTour,
    required this.montantCotisation,
    required this.nombreMembres,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    final seances = nombreSeancesParTour <= 0 ? 1 : nombreSeancesParTour;
    final jour = (jourCotisation == null || jourCotisation!.trim().isEmpty)
        ? 'Mardi'
        : jourCotisation!.trim();
    final montantFmt = TontineProvider.formatMontant(montantCotisation);
    final double parMoisParMembre = switch (frequenceCotisation) {
      'HEBDOMADAIRE' => montantCotisation * 4,
      'QUINZAINE' => montantCotisation * 2,
      _ => montantCotisation,
    };
    final double cagnotteTour = montantCotisation * seances * nombreMembres;
    final String rythmeParMembre = switch (frequenceCotisation) {
      'HEBDOMADAIRE' => '$montantFmt FCFA chaque $jour',
      'QUINZAINE' => '$montantFmt FCFA chaque quinzaine ($jour)',
      'JOURNALIER' => '$montantFmt FCFA / jour',
      _ => '$montantFmt FCFA / mois',
    };
    final String tirage = seances > 1
        ? 'Tirage tous les $seances cotisations = 1 tour'
        : 'Tirage à chaque cotisation = 1 tour';

    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
        border: Border.all(
          color: AppColors.tealProfond.withValues(alpha: 0.25),
          width: AppSizes.authInputBorderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                LucideIcons.repeat,
                size: AppSizes.iconM,
                color: AppColors.tealTeranga,
              ),
              const SizedBox(width: AppSizes.paddingS),
              Expanded(
                child: Text(
                  rythmeParMembre,
                  style: TextStyle(
                    fontSize: AppSizes.fontBody,
                    fontWeight: FontWeight.w800,
                    color: isDarkMode ? AppColors.white : AppColors.textDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.paddingXS),
          Text(
            '${TontineProvider.formatMontant(parMoisParMembre)} FCFA/mois '
            'par membre • Cagnotte du tour : '
            '${TontineProvider.formatMontant(cagnotteTour)} FCFA',
            style: TextStyle(
              fontSize: AppSizes.fontSmall,
              fontWeight: FontWeight.w600,
              color: isDarkMode ? AppColors.white70 : AppColors.textMuted,
            ),
          ),
          const SizedBox(height: AppSizes.paddingXS),
          Text(
            tirage,
            style: TextStyle(
              fontSize: AppSizes.fontSmall,
              color: isDarkMode ? AppColors.white70 : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
