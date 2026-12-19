import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';

class AuthFooterLink extends StatelessWidget {
  final String prompt;
  final String action;
  final VoidCallback onTap;

  const AuthFooterLink({
    super.key,
    required this.prompt,
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          prompt,
          style: TextStyle(
            fontSize: AppSizes.fontBody,
            color: isDark ? AppColors.white70 : AppColors.textMuted,
          ),
        ),
        const SizedBox(width: AppSizes.paddingXS),
        TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(padding: EdgeInsets.zero),
          child: Text(
            action,
            style: const TextStyle(
              fontSize: AppSizes.fontBody,
              fontWeight: FontWeight.w800,
              color: AppColors.tealTeranga,
            ),
          ),
        ),
      ],
    );
  }
}
