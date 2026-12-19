import 'package:flutter/material.dart';
import '../models/cotisation.dart';
import '../providers/tontine_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';

class CotisationTile extends StatelessWidget {
  final Cotisation cotisation;
  final int index;
  final ValueChanged<String> onStatutChanged;

  const CotisationTile({
    super.key,
    required this.cotisation,
    required this.index,
    required this.onStatutChanged,
  });

  static const List<Color> _avatarBgColors = [
    Color(0xFFE2F1EC),
    Color(0xFFFEF3D6),
    Color(0xFFFCE7E4),
    Color(0xFFE3EEF9),
    Color(0xFFEDE7F6),
    Color(0xFFE8F5E9),
  ];

  static const List<Color> _avatarTextColors = [
    AppColors.tealTeranga,
    Color(0xFFB4781A),
    AppColors.terreCuite,
    Color(0xFF2563EB),
    Color(0xFF6D28D9),
    AppColors.success,
  ];

  String _getInitiales(String nomComplet) {
    final parts = nomComplet.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final String statut = cotisation.statutCotisation;
    final Color avatarBg = _avatarBgColors[index % _avatarBgColors.length];
    final Color avatarFg = _avatarTextColors[index % _avatarTextColors.length];

    Color badgeBg;
    Color badgeFg;
    IconData badgeIcon;
    String badgeLabel;

    switch (statut) {
      case 'PAYE':
        badgeBg = AppColors.successBg;
        badgeFg = AppColors.success;
        badgeIcon = Icons.check_rounded;
        badgeLabel = 'Payé';
        break;
      case 'EN_RETARD':
        badgeBg = AppColors.terreCuiteBg;
        badgeFg = AppColors.terreCuite;
        badgeIcon = Icons.error_outline_rounded;
        badgeLabel = 'En retard';
        break;
      case 'EN_ATTENTE':
      default:
        badgeBg = AppColors.neutralBg;
        badgeFg = AppColors.textMuted;
        badgeIcon = Icons.access_time_rounded;
        badgeLabel = 'En attente';
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.paddingS),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingM),
        child: Row(
          children: [
            Container(
              width: AppSizes.avatarSize,
              height: AppSizes.avatarSize,
              decoration: BoxDecoration(color: avatarBg, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: Text(
                _getInitiales(cotisation.participation.nomMembre),
                style: TextStyle(
                  color: avatarFg,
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
                  Text(
                    cotisation.participation.nomMembre,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: AppSizes.fontBody,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${TontineProvider.formatMontant(cotisation.montant)} FCFA',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: AppSizes.fontSmall,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              onSelected: onStatutChanged,
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'PAYE', child: Text('Marquer Payé')),
                PopupMenuItem(value: 'EN_ATTENTE', child: Text('Marquer En attente')),
                PopupMenuItem(value: 'EN_RETARD', child: Text('Marquer En retard')),
              ],
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.paddingM,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(AppSizes.radiusPill),
                ),
                child: Row(
                  children: [
                    Icon(badgeIcon, size: AppSizes.iconS, color: badgeFg),
                    const SizedBox(width: AppSizes.paddingXS),
                    Text(
                      badgeLabel,
                      style: TextStyle(
                        color: badgeFg,
                        fontWeight: FontWeight.w700,
                        fontSize: AppSizes.fontSmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
