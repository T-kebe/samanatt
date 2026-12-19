import 'create_tontine_screen.dart';
import 'tontine_detail_screen.dart';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/tontine.dart';
import '../providers/tontine_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import '../widgets/home/cagnotte_hero_card.dart';
import '../widgets/home/home_header.dart';
import 'profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _formatFrequence(String frequence) {
    switch (frequence) {
      case 'JOURNALIER':
        return 'Journalière';
      case 'HEBDOMADAIRE':
        return 'Hebdomadaire';
      case 'MENSUEL':
      default:
        return 'Mensuelle';
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TontineProvider>();
    final currentUser = provider.utilisateurConnecte;
    final utilisateurId = currentUser?.id;
    if (currentUser == null || utilisateurId == null) {
      return const Scaffold(
        body: Center(
          child: Text('Session expirée. Veuillez vous reconnecter.'),
        ),
      );
    }

    final tontinesEnCours = provider.tontines
        .where((t) => t.statutTontine == 'EN_COURS')
        .toList();

    return Scaffold(
      appBar: HomeHeader(
        userName: currentUser.nomComplet,
        isDarkMode: provider.isDarkMode,
        onToggleTheme: provider.toggleTheme,
        onLogout: () => _logout(context),
        onProfileTap: () => _openProfile(context),
      ),
      body: _buildBody(context, provider, tontinesEnCours, utilisateurId),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateTontineScreen()),
          );
        },
        icon: const Icon(LucideIcons.plus, fontWeight: FontWeight.bold),
        label: const Text(
          'Nouvelle Tontine',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
    );
  }

  void _logout(BuildContext context) {
    final navigator = Navigator.of(context);
    context.read<TontineProvider>().logout();
    navigator.pushNamedAndRemoveUntil('/login', (route) => false);
  }

  void _openProfile(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const ProfileScreen()));
  }

  Widget _buildBody(
    BuildContext context,
    TontineProvider provider,
    List<Tontine> tontinesEnCours,
    int utilisateurId,
  ) {
    if (provider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.tealTeranga),
      );
    }

    if (provider.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingXXL),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                LucideIcons.cloudOff,
                size: 48,
                color: AppColors.terreCuite,
              ),
              const SizedBox(height: AppSizes.paddingM),
              Text(
                provider.errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: AppSizes.fontBody,
                ),
              ),
              const SizedBox(height: AppSizes.paddingL),
              ElevatedButton(
                onPressed: () => provider.chargerTontines(utilisateurId),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.tealTeranga,
                  foregroundColor: AppColors.white,
                ),
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.tealTeranga,
      onRefresh: () => provider.chargerTontines(utilisateurId),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.paddingL,
          AppSizes.paddingS,
          AppSizes.paddingL,
          90,
        ),
        children: [
          CagnotteHeroCard(
            formattedAmount: TontineProvider.formatMontant(
              provider.cagnotteGlobaleActive,
            ),
            activeTontineCount: tontinesEnCours.length,
          ),

          const SizedBox(height: AppSizes.paddingXL),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Mes tontines',
                style: TextStyle(
                  fontSize: AppSizes.fontTitle,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '${tontinesEnCours.length} en cours',
                style: const TextStyle(
                  fontSize: AppSizes.fontSmall,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.paddingM),

          if (provider.tontines.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  'Aucune tontine enregistrée.\nAppuyez sur "+ Nouvelle Tontine" pour commencer.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: AppSizes.fontBody,
                  ),
                ),
              ),
            )
          else
            ...provider.tontines.map(
              (tontine) => _buildTontineCard(context, provider, tontine),
            ),
        ],
      ),
    );
  }

  Widget _buildTontineCard(
    BuildContext context,
    TontineProvider provider,
    Tontine tontine,
  ) {
    final double cagnotteTour = provider.calculerCagnotteTour(tontine);
    final beneficiaire = provider.obtenirBeneficiaireActuel(tontine);
    final int totalTours = tontine.participations.length;
    final bool estTerminee = tontine.statutTontine == 'TERMINEE';

    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.paddingM),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSizes.radiusXL),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TontineDetailScreen(tontine: tontine),
            ),
          );
        },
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
                '${_formatFrequence(tontine.frequence)} • ${TontineProvider.formatMontant(tontine.montantCotisation)} FCFA',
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
                            beneficiaire.nomMembre,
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
