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
import '../widgets/home/tontine_card.dart';
import 'profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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
              (tontine) => TontineCard(
                tontine: tontine,
                cagnotteTour: provider.calculerCagnotteTour(tontine),
                beneficiaire: provider.obtenirBeneficiaireActuel(tontine),
                rythmeLabel: TontineProvider.libelleRythme(tontine),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TontineDetailScreen(tontine: tontine),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
