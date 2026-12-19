import 'package:flutter/material.dart';

import '../../models/utilisateur.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import '../common/initials_avatar.dart';

class ProfileHeaderCard extends StatelessWidget {
  final Utilisateur user;
  final bool isDarkMode;

  const ProfileHeaderCard({
    super.key,
    required this.user,
    required this.isDarkMode,
  });

  String _formatPhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('221') && digits.length == 12) {
      final nationalNumber = digits.substring(3);
      final groups = RegExp(r'^(\d{2})(\d{3})(\d{2})(\d{2})$')
          .firstMatch(nationalNumber);
      if (groups != null) {
        return '+221 ${groups[1]} ${groups[2]} ${groups[3]} ${groups[4]}';
      }
    }
    if (digits.length == 9) {
      final groups = RegExp(r'^(\d{2})(\d{3})(\d{2})(\d{2})$')
          .firstMatch(digits);
      if (groups != null) {
        return '${groups[1]} ${groups[2]} ${groups[3]} ${groups[4]}';
      }
    }
    return phone;
  }

  @override
  Widget build(BuildContext context) {
    final primaryText = isDarkMode ? AppColors.white : AppColors.textDark;
    final roleLabel = user.role == 'ORGANISATEUR' ? 'Organisateur' : user.role;
    final telephone = user.telephone.trim();
    final telephoneLabel =
        telephone.isEmpty || telephone.toUpperCase().startsWith('GOOGLE_')
        ? 'Numéro non renseigné'
        : _formatPhone(telephone);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.paddingXL),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.darkCard : AppColors.cardLight,
        borderRadius: BorderRadius.circular(AppSizes.radiusBanner),
      ),
      child: Column(
        children: [
          InitialsAvatar(
            name: user.nomComplet,
            isDarkMode: isDarkMode,
            diameter: AppSizes.authLogoSize,
            fontSize: AppSizes.fontTitle,
          ),
          const SizedBox(height: AppSizes.paddingM),
          Text(
            user.nomComplet,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: primaryText,
              fontSize: AppSizes.fontTitle,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSizes.paddingXS),
          Text(
            telephoneLabel,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: AppSizes.fontBody,
            ),
          ),
          const SizedBox(height: AppSizes.paddingM),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.paddingM,
              vertical: AppSizes.paddingXS,
            ),
            decoration: BoxDecoration(
              color: isDarkMode ? AppColors.white12 : AppColors.successBg,
              borderRadius: BorderRadius.circular(AppSizes.radiusPill),
            ),
            child: Text(
              roleLabel,
              style: TextStyle(
                color: isDarkMode ? AppColors.white : AppColors.success,
                fontSize: AppSizes.fontSmall,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
