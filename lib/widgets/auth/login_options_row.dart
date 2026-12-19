import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';

class LoginOptionsRow extends StatelessWidget {
  final VoidCallback onForgotPassword;

  const LoginOptionsRow({super.key, required this.onForgotPassword});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSizes.paddingS,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              LucideIcons.shieldCheck,
              size: AppSizes.iconS,
              color: AppColors.success,
            ),
            const SizedBox(width: AppSizes.paddingXS),
            Text(
              'Session sécurisée',
              style: TextStyle(
                fontSize: AppSizes.fontSmall,
                color: isDark ? AppColors.white70 : AppColors.textMuted,
              ),
            ),
          ],
        ),
        TextButton(
          onPressed: onForgotPassword,
          style: TextButton.styleFrom(padding: EdgeInsets.zero),
          child: const Text(
            'Mot de passe oublié ?',
            style: TextStyle(
              fontSize: AppSizes.fontSmall,
              fontWeight: FontWeight.w700,
              color: AppColors.tealTeranga,
            ),
          ),
        ),
      ],
    );
  }
}
