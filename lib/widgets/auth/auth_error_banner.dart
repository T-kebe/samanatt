import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';

class AuthErrorBanner extends StatelessWidget {
  final String message;

  const AuthErrorBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        color: AppColors.terreCuiteBg,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        border: Border.all(color: AppColors.terreCuiteBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            LucideIcons.circleAlert,
            color: AppColors.terreCuite,
            size: AppSizes.iconM,
          ),
          const SizedBox(width: AppSizes.paddingS),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: AppSizes.fontSmall,
                color: AppColors.terreCuite,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
