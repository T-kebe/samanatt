import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';

class RegisterProgressHeader extends StatelessWidget {
  final bool isDarkMode;
  final VoidCallback onBack;

  const RegisterProgressHeader({
    super.key,
    required this.isDarkMode,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDarkMode
            ? Brightness.light
            : Brightness.dark,
        statusBarBrightness: isDarkMode ? Brightness.dark : Brightness.light,
      ),
      child: Container(
        width: double.infinity,
        color: Colors.transparent,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.paddingL,
              AppSizes.paddingM,
              AppSizes.paddingL,
              AppSizes.paddingL,
            ),
            child: Row(
              children: [
                Container(
                  width: AppSizes.authBackButtonSize,
                  height: AppSizes.authBackButtonSize,
                  decoration: BoxDecoration(
                    color: isDarkMode ? AppColors.darkBg : AppColors.white,
                    borderRadius: BorderRadius.circular(AppSizes.radiusM),
                    border: Border.all(
                      color: isDarkMode
                          ? AppColors.white12
                          : AppColors.borderLight,
                    ),
                  ),
                  child: IconButton(
                    onPressed: onBack,
                    padding: EdgeInsets.zero,
                    alignment: Alignment.center,
                    constraints: const BoxConstraints.expand(),
                    icon: Icon(
                      LucideIcons.chevronLeft,
                      color: isDarkMode ? AppColors.white : AppColors.textDark,
                      size: AppSizes.iconM,
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.paddingM),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: AppSizes.authProgressBarHeight,
                          decoration: BoxDecoration(
                            color: AppColors.tealProfond,
                            borderRadius: BorderRadius.circular(
                              AppSizes.authProgressBarRadius,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSizes.paddingS),
                      Expanded(
                        child: Container(
                          height: AppSizes.authProgressBarHeight,
                          decoration: BoxDecoration(
                            color: AppColors.segmentInactive,
                            borderRadius: BorderRadius.circular(
                              AppSizes.authProgressBarRadius,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
