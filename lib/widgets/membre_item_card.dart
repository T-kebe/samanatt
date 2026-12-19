import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/participation.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';

class MembreItemCard extends StatelessWidget {
  final Participation participation;
  final bool isManualMode;
  final bool canMoveUp;
  final bool canMoveDown;
  final VoidCallback onSetUrgence;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final VoidCallback onDelete;

  const MembreItemCard({
    super.key,
    required this.participation,
    required this.isManualMode,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.onSetUrgence,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final bool estPremier = participation.ordrePassage == 1;

    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.paddingS),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.paddingM,
          vertical: AppSizes.paddingS,
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: estPremier
                  ? AppColors.orSoleil
                  : AppColors.tealTeranga,
              child: Text(
                '${participation.ordrePassage}',
                style: TextStyle(
                  color: estPremier ? AppColors.textDark : AppColors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: AppSizes.fontBody,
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
                      Flexible(
                        child: Text(
                          participation.nomMembre,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: AppSizes.fontBody,
                          ),
                        ),
                      ),
                      if (estPremier && isManualMode) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.terreCuiteBg,
                            borderRadius: BorderRadius.circular(
                              AppSizes.radiusPill,
                            ),
                          ),
                          child: const Text(
                            'Urgence',
                            style: TextStyle(
                              color: AppColors.terreCuite,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    participation.telephoneMembre,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: AppSizes.fontSmall,
                    ),
                  ),
                ],
              ),
            ),
            if (isManualMode) ...[
              if (!estPremier)
                IconButton(
                  tooltip: 'Passer en 1er (Urgence)',
                  onPressed: onSetUrgence,
                  icon: const Icon(
                    LucideIcons.triangleAlert,
                    color: AppColors.terreCuite,
                    size: AppSizes.iconM,
                  ),
                ),
              IconButton(
                onPressed: canMoveUp ? onMoveUp : null,
                icon: const Icon(
                  LucideIcons.chevronUp,
                  size: AppSizes.iconL,
                ),
              ),
              IconButton(
                onPressed: canMoveDown ? onMoveDown : null,
                icon: const Icon(
                  LucideIcons.chevronDown,
                  size: AppSizes.iconL,
                ),
              ),
            ],
            IconButton(
              onPressed: onDelete,
              icon: const Icon(
                LucideIcons.trash2,
                color: AppColors.terreCuite,
                size: AppSizes.iconM,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
