import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import '../common/samanatt_logo.dart';

class AuthHeader extends StatelessWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const AuthHeader({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(AppSizes.radiusBanner),
        bottomRight: Radius.circular(AppSizes.radiusBanner),
      ),
      child: Container(
        width: double.infinity,
        color: AppColors.tealProfond,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: -AppSizes.paddingXXL,
              right: -AppSizes.paddingXXL,
              child: Container(
                width: AppSizes.authHeaderCircleLargeSize,
                height: AppSizes.authHeaderCircleLargeSize,
                decoration: BoxDecoration(
                  color: AppColors.white06,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.white18,
                    width: AppSizes.authHeaderCircleBorderWidth,
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -AppSizes.paddingXXL,
              left: -AppSizes.paddingXXL,
              child: Container(
                width: AppSizes.authHeaderCircleSmallSize,
                height: AppSizes.authHeaderCircleSmallSize,
                decoration: BoxDecoration(
                  color: AppColors.white06,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.authHeaderCircleBorder,
                    width: AppSizes.authHeaderCircleBorderWidth,
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSizes.paddingXL,
                topInset + AppSizes.paddingM,
                AppSizes.paddingXL,
                AppSizes.paddingXXL,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SamanattLogo(
                    width: AppSizes.authHeaderLogoWidth,
                    height: AppSizes.authHeaderLogoHeight,
                    circleSize: AppSizes.authHeaderLogoCircleSize,
                  ),
                  const SizedBox(height: AppSizes.authLogoTitleSpacing),
                  RichText(
                    textAlign: TextAlign.center,
                    text: const TextSpan(
                      style: TextStyle(
                        fontSize: AppSizes.authBrandTitleSize,
                        fontWeight: FontWeight.w800,
                        letterSpacing: AppSizes.authBrandLetterSpacing,
                      ),
                      children: [
                        TextSpan(
                          text: 'Sama',
                          style: TextStyle(color: AppColors.white),
                        ),
                        TextSpan(
                          text: 'Natt',
                          style: TextStyle(color: AppColors.orSoleil),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSizes.paddingXS),
                  Text(
                    'Vos tontines, en toute confiance',
                    style: TextStyle(
                      fontSize: AppSizes.authBrandSubtitleSize,
                      color: AppColors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: topInset + AppSizes.paddingS,
              right: AppSizes.paddingS,
              child: IconButton(
                onPressed: onToggleTheme,
                icon: Icon(
                  isDarkMode ? LucideIcons.sun : LucideIcons.moon,
                  color: AppColors.white70,
                  size: AppSizes.iconM,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
