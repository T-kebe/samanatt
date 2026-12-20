import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import 'rythme_recap_card.dart';

class RythmeCotisationsSection extends StatelessWidget {
  final String frequenceCotisation;
  final String jourCotisation;
  final bool tirageMensuel;
  final bool isDarkMode;
  final double montantCotisation;
  final int nombreMembres;
  final ValueChanged<String> onFrequenceChanged;
  final ValueChanged<String> onJourChanged;
  final ValueChanged<bool> onTirageMensuelChanged;

  const RythmeCotisationsSection({
    super.key,
    required this.frequenceCotisation,
    required this.jourCotisation,
    required this.tirageMensuel,
    required this.isDarkMode,
    required this.montantCotisation,
    required this.nombreMembres,
    required this.onFrequenceChanged,
    required this.onJourChanged,
    required this.onTirageMensuelChanged,
  });

  static const List<(String, String)> _frequences = [
    ('HEBDOMADAIRE', 'Hebdomadaire'),
    ('QUINZAINE', 'Quinzaine'),
    ('MENSUELLE', 'Mensuelle'),
  ];

  static const List<String> _jours = [
    'Lundi',
    'Mardi',
    'Mercredi',
    'Jeudi',
    'Vendredi',
    'Samedi',
    'Dimanche',
  ];

  int get _nombreSeancesParTour {
    if (frequenceCotisation == 'HEBDOMADAIRE') return tirageMensuel ? 4 : 1;
    if (frequenceCotisation == 'QUINZAINE') return tirageMensuel ? 2 : 1;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final avecJour =
        frequenceCotisation == 'HEBDOMADAIRE' ||
        frequenceCotisation == 'QUINZAINE';
    final libelleTirageMensuel = frequenceCotisation == 'QUINZAINE'
        ? 'Tirage mensuel (2 cotisations = 1 tour)'
        : 'Tirage mensuel (4 cotisations = 1 tour)';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              LucideIcons.calendarClock,
              size: AppSizes.iconM,
              color: AppColors.tealTeranga,
            ),
            const SizedBox(width: AppSizes.paddingS),
            const Expanded(
              child: Text(
                'Rythme des cotisations & tirage',
                style: TextStyle(
                  fontSize: AppSizes.fontSubtitle,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.paddingM),
        const Text(
          'Fréquence des cotisations',
          style: TextStyle(
            fontSize: AppSizes.fontSmall,
            fontWeight: FontWeight.w700,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: AppSizes.paddingS),
        Wrap(
          spacing: AppSizes.paddingS,
          runSpacing: AppSizes.paddingS,
          children: [
            for (final (valeur, libelle) in _frequences)
              _buildRythmeChip(
                label: libelle,
                selected: frequenceCotisation == valeur,
                onSelected: () => onFrequenceChanged(valeur),
              ),
          ],
        ),
        if (avecJour) ...[
          const SizedBox(height: AppSizes.paddingM),
          const Text(
            'Jour de versement',
            style: TextStyle(
              fontSize: AppSizes.fontSmall,
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: AppSizes.paddingS),
          Wrap(
            spacing: AppSizes.paddingS,
            runSpacing: AppSizes.paddingS,
            children: [
              for (final jour in _jours)
                _buildRythmeChip(
                  label: jour,
                  selected: jourCotisation == jour,
                  onSelected: () => onJourChanged(jour),
                ),
            ],
          ),
          const SizedBox(height: AppSizes.paddingM),
          const Text(
            'Cadence du tirage au sort',
            style: TextStyle(
              fontSize: AppSizes.fontSmall,
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: AppSizes.paddingS),
          Wrap(
            spacing: AppSizes.paddingS,
            runSpacing: AppSizes.paddingS,
            children: [
              _buildRythmeChip(
                label: 'À chaque cotisation (1 séance)',
                selected: !tirageMensuel,
                onSelected: () => onTirageMensuelChanged(false),
              ),
              _buildRythmeChip(
                label: libelleTirageMensuel,
                selected: tirageMensuel,
                onSelected: () => onTirageMensuelChanged(true),
              ),
            ],
          ),
        ],
        const SizedBox(height: AppSizes.paddingM),
        RythmeRecapCard(
          frequenceCotisation: frequenceCotisation,
          jourCotisation: avecJour ? jourCotisation : null,
          nombreSeancesParTour: _nombreSeancesParTour,
          montantCotisation: montantCotisation,
          nombreMembres: nombreMembres,
          isDarkMode: isDarkMode,
        ),
      ],
    );
  }

  Widget _buildRythmeChip({
    required String label,
    required bool selected,
    required VoidCallback onSelected,
  }) {
    final bordure = selected
        ? AppColors.tealProfond
        : (isDarkMode ? AppColors.white12 : AppColors.borderLight);
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: AppColors.tealProfond,
      backgroundColor: isDarkMode ? AppColors.darkCard : AppColors.white,
      checkmarkColor: AppColors.white,
      side: BorderSide(color: bordure, width: AppSizes.authInputBorderWidth),
      labelStyle: TextStyle(
        fontWeight: FontWeight.w700,
        color: selected
            ? AppColors.white
            : (isDarkMode ? AppColors.white : AppColors.textDark),
      ),
      onSelected: (_) => onSelected(),
    );
  }
}
