import '../widgets/ordre_passage_tab.dart';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/tontine.dart';
import '../providers/tontine_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import '../widgets/beneficiaire_banner.dart';
import '../widgets/cotisation_tile.dart';
import '../widgets/tontine/tontine_rythme_banner.dart';

class TontineDetailScreen extends StatefulWidget {
  final Tontine tontine;

  const TontineDetailScreen({super.key, required this.tontine});

  @override
  State<TontineDetailScreen> createState() => _TontineDetailScreenState();
}

class _TontineDetailScreenState extends State<TontineDetailScreen> {
  int _selectedTab = 0; // 0 = Cotisations du tour, 1 = Ordre de passage

  @override
  void initState() {
    super.initState();
    final tontineId = widget.tontine.id;
    final provider = context.read<TontineProvider>();
    final utilisateurId = provider.utilisateurConnecte?.id;
    if (tontineId != null && utilisateurId != null) {
      Future.microtask(
        () => provider.chargerCotisations(tontineId, utilisateurId),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TontineProvider>();
    final tontine = provider.tontines.firstWhere(
      (t) => t.id == widget.tontine.id,
      orElse: () => widget.tontine,
    );

    final beneficiaire = provider.obtenirBeneficiaireActuel(tontine);
    final double cagnotteTotale = provider.calculerCagnotteTour(tontine);
    final cotisations = provider.cotisationsActuelles;

    final int nbPayes = cotisations
        .where((c) => c.statutCotisation == 'PAYE')
        .length;
    final int nbAttente = cotisations
        .where((c) => c.statutCotisation == 'EN_ATTENTE')
        .length;
    final int nbRetard = cotisations
        .where((c) => c.statutCotisation == 'EN_RETARD')
        .length;

    final double montantCollecte = cotisations
        .where((c) => c.statutCotisation == 'PAYE')
        .fold(0.0, (sum, c) => sum + c.montant);

    final bool toutEstPaye =
        cotisations.isNotEmpty && nbPayes == cotisations.length;
    final bool estTerminee = tontine.statutTontine == 'TERMINEE';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          tontine.nomTontine,
          style: const TextStyle(
            fontSize: AppSizes.fontTitle,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSizes.paddingL),
              children: [
                BeneficiaireBanner(
                  tontine: tontine,
                  beneficiaire: beneficiaire,
                  montantCollecte: montantCollecte,
                  cagnotteTotale: cagnotteTotale,
                ),
                const SizedBox(height: AppSizes.paddingM),
                TontineRythmeBanner(
                  tontine: tontine,
                  isDarkMode: provider.isDarkMode,
                ),
                const SizedBox(height: AppSizes.paddingL),
                _buildTabSelector(provider.isDarkMode),
                const SizedBox(height: AppSizes.paddingM),
                if (_selectedTab == 0) ...[
                  _buildStatusCounters(nbPayes, nbAttente, nbRetard),
                  const SizedBox(height: AppSizes.paddingM),
                  if (provider.isLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(AppSizes.paddingXXL),
                        child: CircularProgressIndicator(
                          color: AppColors.tealTeranga,
                        ),
                      ),
                    )
                  else
                    ...cotisations.asMap().entries.map(
                      (entry) => CotisationTile(
                        cotisation: entry.value,
                        index: entry.key,
                        onStatutChanged: (statut) => provider
                            .changerStatutCotisation(entry.value, statut),
                      ),
                    ),
                ] else
                  OrdrePassageTab(tontine: tontine),
              ],
            ),
          ),
          if (!estTerminee)
            _buildCloturerButton(
              provider,
              tontine,
              toutEstPaye,
              nbPayes,
              cotisations.length,
            ),
        ],
      ),
    );
  }

  Widget _buildTabSelector(bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingXS),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : AppColors.neutralBg,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
      ),
      child: Row(
        children: [
          _buildTabButton('Cotisations du tour', 0, isDarkMode),
          _buildTabButton('Ordre de passage', 1, isDarkMode),
        ],
      ),
    );
  }

  Widget _buildTabButton(String title, int index, bool isDarkMode) {
    final bool isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? (isDarkMode ? AppColors.tealTeranga : AppColors.white)
                : AppColors.transparent,
            borderRadius: BorderRadius.circular(AppSizes.radiusS),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: AppSizes.fontSmall,
              color: isSelected
                  ? (isDarkMode ? AppColors.white : AppColors.textDark)
                  : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusCounters(int payes, int attente, int retard) {
    return Row(
      children: [
        _buildDotCounter(
          AppColors.success,
          '$payes payé${payes > 1 ? 's' : ''}',
        ),
        const SizedBox(width: AppSizes.paddingM),
        _buildDotCounter(AppColors.textMuted, '$attente en attente'),
        const SizedBox(width: AppSizes.paddingM),
        _buildDotCounter(AppColors.terreCuite, '$retard en retard'),
      ],
    );
  }

  Widget _buildDotCounter(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: AppSizes.fontSmall,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildCloturerButton(
    TontineProvider provider,
    Tontine tontine,
    bool toutEstPaye,
    int nbPayes,
    int total,
  ) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingL),
        child: SizedBox(
          width: double.infinity,
          height: AppSizes.buttonHeight,
          child: ElevatedButton.icon(
            onPressed: toutEstPaye && tontine.id != null
                ? () async {
                    final ok = await provider.cloturerTour(tontine.id!);
                    if (ok && mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Tour clôturé avec succès !'),
                          backgroundColor: AppColors.tealTeranga,
                        ),
                      );
                    }
                  }
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.tealTeranga,
              foregroundColor: AppColors.white,
              disabledBackgroundColor: AppColors.segmentInactive,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusL),
              ),
            ),
            icon: const Icon(LucideIcons.check),
            label: Text(
              toutEstPaye
                  ? 'Clôturer le tour et passer au suivant'
                  : 'En attente de toutes les cotisations ($nbPayes/$total)',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }
}
