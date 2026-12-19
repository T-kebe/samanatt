import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/tontine_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import '../widgets/profile/profile_header_card.dart';
import '../widgets/profile/profile_logout_button.dart';
import '../widgets/profile/profile_phone_section.dart';
import '../widgets/profile/profile_preference_tile.dart';
import '../widgets/profile/profile_stats_section.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TontineProvider>();
    final currentUser = provider.utilisateurConnecte;
    if (currentUser == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Mon profil')),
        body: const Center(child: Text('Aucun utilisateur connecté')),
      );
    }

    final activeTontineCount = provider.tontines
        .where((tontine) => tontine.statutTontine == 'EN_COURS')
        .length;
    final managedAmount = TontineProvider.formatMontant(
      provider.cagnotteGlobaleActive,
    );
    final primaryText = provider.isDarkMode
        ? AppColors.white
        : AppColors.textDark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Mon profil',
          style: TextStyle(
            color: primaryText,
            fontSize: AppSizes.fontSubtitle,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.authMaxWidth),
            child: ListView(
              padding: const EdgeInsets.all(AppSizes.paddingL),
              children: [
                ProfileHeaderCard(
                  user: currentUser,
                  isDarkMode: provider.isDarkMode,
                ),
                const SizedBox(height: AppSizes.paddingS),
                ProfilePhoneSection(
                  telephone: currentUser.telephone,
                  canEdit: provider.hasGoogleSession,
                  isDarkMode: provider.isDarkMode,
                  isLoading: provider.isLoading,
                  onSubmit: (telephone) =>
                      _updateTelephone(provider, telephone),
                ),
                const SizedBox(height: AppSizes.paddingXL),
                ProfileStatsSection(
                  activeTontineCount: activeTontineCount,
                  managedAmount: managedAmount,
                  isDarkMode: provider.isDarkMode,
                ),
                const SizedBox(height: AppSizes.paddingXL),
                Text(
                  'Préférences',
                  style: TextStyle(
                    color: primaryText,
                    fontSize: AppSizes.fontSubtitle,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppSizes.paddingM),
                ProfilePreferenceTile(
                  isDarkMode: provider.isDarkMode,
                  onThemeChanged: (_) => provider.toggleTheme(),
                ),
                const SizedBox(height: AppSizes.paddingXXL),
                ProfileLogoutButton(onLogout: () => _logout(context)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _logout(BuildContext context) {
    final navigator = Navigator.of(context);
    context.read<TontineProvider>().logout();
    navigator.pushNamedAndRemoveUntil('/login', (route) => false);
  }

  Future<String?> _updateTelephone(
    TontineProvider provider,
    String telephone,
  ) async {
    final success = await provider.updateTelephone(telephone);
    return success
        ? null
        : provider.errorMessage ?? 'Impossible de modifier le numéro.';
  }
}
