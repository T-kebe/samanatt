import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/tontine.dart';
import '../models/participation.dart';
import '../providers/tontine_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import 'roulette_tirage_dialog.dart';

class OrdrePassageTab extends StatelessWidget {
  final Tontine tontine;

  const OrdrePassageTab({super.key, required this.tontine});

  Future<void> _tirerBeneficiaireRoulette(
    BuildContext context,
    TontineProvider provider,
    List<Participation> eligibles,
  ) async {
    if (eligibles.length < 2 || tontine.id == null) return;

    final resultat = await showDialog<List<Participation>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => RouletteTirageDialog(participants: eligibles),
    );

    if (resultat != null && resultat.isNotEmpty && resultat.first.id != null) {
      final gagnant = resultat.first;
      final ok = await provider.definirBeneficiaireActuel(
        tontine.id!,
        gagnant.id!,
      );
      if (ok && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${gagnant.nomMembre} désigné(e) par tirage au sort !',
            ),
            backgroundColor: AppColors.tealTeranga,
          ),
        );
      }
    }
  }

  Future<void> _passerEnUrgence(
    BuildContext context,
    TontineProvider provider,
    Participation membre,
  ) async {
    if (tontine.id == null || membre.id == null) return;

    final ok = await provider.definirBeneficiaireActuel(
      tontine.id!,
      membre.id!,
    );
    if (ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${membre.nomMembre} passe bénéficiaire en urgence !'),
          backgroundColor: AppColors.terreCuite,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TontineProvider>();
    final bool estTerminee = tontine.statutTontine == 'TERMINEE';

    final sorted = List<Participation>.from(tontine.participations)
      ..sort((a, b) => a.ordrePassage.compareTo(b.ordrePassage));

    // Membres qui n'ont pas encore encaissé (éligibles à la roulette ou à l'urgence)
    final eligibles = sorted.where((p) => !p.aDejaEncaisse).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!estTerminee && eligibles.length >= 2)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSizes.paddingM),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () =>
                    _tirerBeneficiaireRoulette(context, provider, eligibles),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.orSoleilBg,
                  foregroundColor: AppColors.textDark,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusM),
                  ),
                ),
                icon: const Icon(
                  LucideIcons.dice5,
                  color: AppColors.orSoleil,
                ),
                label: const Text(
                  'Tirer au sort le bénéficiaire du tour',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ),
        ...sorted.map((p) {
          final bool isActuel =
              p.ordrePassage == tontine.tourActuel && !estTerminee;
          final bool peutPasserUrgence =
              !estTerminee && !isActuel && !p.aDejaEncaisse;

          return Card(
            margin: const EdgeInsets.only(bottom: AppSizes.paddingS),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: isActuel
                    ? AppColors.orSoleil
                    : (p.aDejaEncaisse
                          ? AppColors.successBg
                          : AppColors.neutralBg),
                child: Text(
                  '${p.ordrePassage}',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: isActuel
                        ? AppColors.textDark
                        : (p.aDejaEncaisse
                              ? AppColors.success
                              : AppColors.textMuted),
                  ),
                ),
              ),
              title: Text(
                p.nomMembre,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(p.telephoneMembre),
              trailing: peutPasserUrgence
                  ? TextButton.icon(
                      onPressed: () => _passerEnUrgence(context, provider, p),
                      style: TextButton.styleFrom(
                        backgroundColor: AppColors.terreCuiteBg,
                        foregroundColor: AppColors.terreCuite,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                      ),
                      icon: const Icon(
                        LucideIcons.triangleAlert,
                        size: AppSizes.iconS,
                      ),
                      label: const Text(
                        'Urgence',
                        style: TextStyle(
                          fontSize: AppSizes.fontCaption,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    )
                  : Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.paddingM,
                        vertical: AppSizes.paddingXS,
                      ),
                      decoration: BoxDecoration(
                        color: isActuel
                            ? AppColors.orSoleilBg
                            : (p.aDejaEncaisse
                                  ? AppColors.successBg
                                  : AppColors.neutralBg),
                        borderRadius: BorderRadius.circular(
                          AppSizes.radiusPill,
                        ),
                      ),
                      child: Text(
                        isActuel
                            ? 'Bénéficiaire actuel'
                            : (p.aDejaEncaisse ? 'A encaissé' : 'À venir'),
                        style: TextStyle(
                          fontSize: AppSizes.fontCaption,
                          fontWeight: FontWeight.w700,
                          color: isActuel
                              ? AppColors.textDark
                              : (p.aDejaEncaisse
                                    ? AppColors.success
                                    : AppColors.textMuted),
                        ),
                      ),
                    ),
            ),
          );
        }),
      ],
    );
  }
}
