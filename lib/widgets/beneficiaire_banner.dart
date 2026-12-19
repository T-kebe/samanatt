import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/tontine.dart';
import '../models/participation.dart';
import '../providers/tontine_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';

class BeneficiaireBanner extends StatelessWidget {
  final Tontine tontine;
  final Participation? beneficiaire;
  final double montantCollecte;
  final double cagnotteTotale;

  const BeneficiaireBanner({
    super.key,
    required this.tontine,
    required this.beneficiaire,
    required this.montantCollecte,
    required this.cagnotteTotale,
  });

  String _getInitiales(String nomComplet) {
    final parts = nomComplet.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final double ratio = cagnotteTotale > 0
        ? (montantCollecte / cagnotteTotale).clamp(0.0, 1.0)
        : 0.0;
    final int pourcentage = (ratio * 100).round();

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
          Text(
            'BÉNÉFICIAIRE DU TOUR ${tontine.tourActuel} / ${tontine.participations.length}',
            style: const TextStyle(
              color: AppColors.white70,
              fontSize: AppSizes.fontCaption,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: AppSizes.paddingM),
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: AppColors.orSoleil,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  _getInitiales(beneficiaire?.nomMembre ?? ''),
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w800,
                    fontSize: AppSizes.fontSubtitle,
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.paddingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          LucideIcons.award,
                          color: AppColors.orSoleil,
                          size: AppSizes.iconM,
                        ),
                        const SizedBox(width: AppSizes.paddingXS),
                        Flexible(
                          child: Text(
                            beneficiaire?.nomMembre ?? 'Non défini',
                            style: const TextStyle(
                              color: AppColors.white,
                              fontSize: AppSizes.fontTitle,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Reçoit ${TontineProvider.formatMontant(cagnotteTotale)} FCFA',
                      style: const TextStyle(
                        color: AppColors.white70,
                        fontSize: AppSizes.fontSmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.paddingL),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${TontineProvider.formatMontant(montantCollecte)} FCFA collectés',
                style: const TextStyle(
                  color: AppColors.orSoleil,
                  fontWeight: FontWeight.w800,
                  fontSize: AppSizes.fontSmall,
                ),
              ),
              Text(
                'sur ${TontineProvider.formatMontant(cagnotteTotale)} • $pourcentage %',
                style: const TextStyle(
                  color: AppColors.white70,
                  fontSize: AppSizes.fontCaption,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.paddingS),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.radiusS),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 7,
              backgroundColor: AppColors.white18,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.orSoleil,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
