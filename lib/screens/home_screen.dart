import 'create_tontine_screen.dart';
import 'tontine_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/tontine.dart';
import '../providers/tontine_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<TontineProvider>().chargerTontines());
  }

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
    final tontinesEnCours =
        provider.tontines.where((t) => t.statutTontine == 'EN_COURS').toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: AppSizes.logoBoxSize,
              height: AppSizes.logoBoxSize,
              decoration: BoxDecoration(
                color: AppColors.tealTeranga,
                borderRadius: BorderRadius.circular(AppSizes.radiusM),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    left: AppSizes.paddingS,
                    child: Container(
                      width: AppSizes.logoCircleSize,
                      height: AppSizes.logoCircleSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2.2),
                      ),
                    ),
                  ),
                  Positioned(
                    right: AppSizes.paddingS,
                    child: Container(
                      width: AppSizes.logoCircleSize,
                      height: AppSizes.logoCircleSize,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.orSoleil,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSizes.paddingM),
            RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontSize: AppSizes.fontAppBar,
                  fontWeight: FontWeight.w800,
                ),
                children: [
                  TextSpan(
                    text: 'Sama',
                    style: TextStyle(
                      color: provider.isDarkMode ? Colors.white : AppColors.textDark,
                    ),
                  ),
                  const TextSpan(
                    text: 'Natt',
                    style: TextStyle(color: AppColors.orSoleil),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: AppSizes.paddingM),
            decoration: BoxDecoration(
              color: provider.isDarkMode ? AppColors.darkCard : AppColors.cardLight,
              shape: BoxShape.circle,
              border: Border.all(
                color: provider.isDarkMode ? Colors.white12 : AppColors.borderLight,
              ),
            ),
            child: IconButton(
              onPressed: provider.toggleTheme,
              icon: Icon(
                provider.isDarkMode ? Icons.light_mode_rounded : Icons.nightlight_round,
                size: AppSizes.iconM,
              ),
            ),
          ),
        ],
      ),
      body: _buildBody(provider, tontinesEnCours),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateTontineScreen()),
            );
        },
        icon: const Icon(Icons.add_rounded, fontWeight: FontWeight.bold),
        label: const Text(
          'Nouvelle Tontine',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
    );
  }

  Widget _buildBody(TontineProvider provider, List<Tontine> tontinesEnCours) {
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
                Icons.cloud_off_rounded,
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
                onPressed: provider.chargerTontines,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.tealTeranga,
                  foregroundColor: Colors.white,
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
      onRefresh: provider.chargerTontines,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.paddingL,
          AppSizes.paddingS,
          AppSizes.paddingL,
          90,
        ),
        children: [
          Container(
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
                const Text(
                  'CAGNOTTE GLOBALE ACTIVE',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: AppSizes.fontCaption,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: AppSizes.paddingXS),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      TontineProvider.formatMontant(provider.cagnotteGlobaleActive),
                      style: const TextStyle(
                        color: AppColors.orSoleil,
                        fontSize: AppSizes.fontHeroAmount,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: AppSizes.paddingS),
                    const Text(
                      'FCFA',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: AppSizes.fontBody,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.paddingM),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.paddingM,
                    vertical: AppSizes.paddingS,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(AppSizes.radiusPill),
                  ),
                  child: Text(
                    '${tontinesEnCours.length} tontine${tontinesEnCours.length > 1 ? 's' : ''} active${tontinesEnCours.length > 1 ? 's' : ''}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: AppSizes.fontSmall,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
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
                      color: estTerminee ? AppColors.neutralBg : AppColors.successBg,
                      borderRadius: BorderRadius.circular(AppSizes.radiusPill),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          estTerminee ? Icons.flag_rounded : Icons.check_rounded,
                          size: AppSizes.iconS,
                          color: estTerminee ? AppColors.textMuted : AppColors.success,
                        ),
                        const SizedBox(width: AppSizes.paddingXS),
                        Text(
                          estTerminee ? 'Terminée' : 'En cours',
                          style: TextStyle(
                            color: estTerminee ? AppColors.textMuted : AppColors.success,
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
                            Icons.workspace_premium_rounded,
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
                          final bool isCompleted = (i + 1) <= tontine.tourActuel;
                          return Expanded(
                            child: Container(
                              height: AppSizes.progressSegmentHeight,
                              margin: EdgeInsets.only(
                                right: i == totalTours - 1 ? 0 : AppSizes.paddingXS,
                              ),
                              decoration: BoxDecoration(
                                color: isCompleted
                                    ? AppColors.tealTeranga
                                    : AppColors.segmentInactive,
                                borderRadius: BorderRadius.circular(AppSizes.radiusS),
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

