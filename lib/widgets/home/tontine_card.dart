import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../models/participation.dart';
import '../../models/tontine.dart';
import '../../providers/tontine_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';

class TontineCard extends StatelessWidget {
  final Tontine tontine;
  final double cagnotteTour;
  final Participation? beneficiaire;
  final String rythmeLabel;
  final VoidCallback onTap;

  const TontineCard({
    super.key,
    required this.tontine,
    required this.cagnotteTour,
    required this.beneficiaire,
    required this.rythmeLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final int totalTours = tontine.participations.length;
    final bool estTerminee = tontine.statutTontine == 'TERMINEE';

    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.paddingM),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSizes.radiusXL),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      tontine.nomTontine,
                      style: const TextStyle(
                        fontSize: AppSizes.fontSubtitle,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.paddingM,
                      vertical: AppSizes.paddingXS,
                    ),
                    decoration: BoxDecoration(
                      color: estTerminee
                          ? AppColors.neutralBg
                          : AppColors.successBg,
                      borderRadius: BorderRadius.circular(AppSizes.radiusPill),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          estTerminee ? LucideIcons.flag : LucideIcons.check,
                          size: AppSizes.iconS,
                          color: estTerminee
                              ? AppColors.textMuted
                              : AppColors.success,
                        ),
                        const SizedBox(width: AppSizes.paddingXS),
                        Text(
                          estTerminee ? 'Terminée' : 'En cours',
                          style: TextStyle(
                            color: estTerminee
                                ? AppColors.textMuted
                                : AppColors.success,
                            fontWeight: FontWeight.bold,
                            fontSize: AppSizes.fontSmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.paddingXS),
              Text(
                rythmeLabel,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: AppSizes.fontSmall,
                ),
              ),
              const SizedBox(height: AppSizes.paddingM),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Cagnotte du tour',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: AppSizes.fontCaption,
                        ),
                      ),
                      const SizedBox(height: 2),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: TontineProvider.formatMontant(cagnotteTour),
                              style: const TextStyle(
                                color: AppColors.orSoleil,
                                fontSize: AppSizes.fontTitle,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const TextSpan(
                              text: ' FCFA',
                              style: TextStyle(
                                color: AppColors.orSoleil,
                                fontSize: AppSizes.fontSmall,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (beneficiaire != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.paddingM,
                        vertical: AppSizes.paddingS,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.orSoleilBg,
                        borderRadius: BorderRadius.circular(AppSizes.radiusM),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            LucideIcons.award,
                            color: AppColors.orSoleil,
                            size: AppSizes.iconM,
                          ),
                          const SizedBox(width: AppSizes.paddingXS),
                          Text(
                            beneficiaire!.nomMembre,
                            style: const TextStyle(
                              color: AppColors.textDark,
                              fontWeight: FontWeight.w700,
                              fontSize: AppSizes.fontSmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSizes.paddingM),
              if (totalTours > 0)
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: List.generate(totalTours, (i) {
                          final bool isCompleted =
                              (i + 1) <= tontine.tourActuel;
                          return Expanded(
                            child: Container(
                              height: AppSizes.progressSegmentHeight,
                              margin: EdgeInsets.only(
                                right: i == totalTours - 1
                                    ? 0
                                    : AppSizes.paddingXS,
                              ),
                              decoration: BoxDecoration(
                                color: isCompleted
                                    ? AppColors.tealTeranga
                                    : AppColors.segmentInactive,
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radiusS,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(width: AppSizes.paddingM),
                    Text(
                      'Tour ${tontine.tourActuel} / $totalTours',
                      style: const TextStyle(
                        fontSize: AppSizes.fontSmall,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
