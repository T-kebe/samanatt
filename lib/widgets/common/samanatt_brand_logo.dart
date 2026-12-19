// TODO: Remplacer par Image.asset('assets/images/samanatt_logo.png') dès réception du logo définitif
import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import 'samanatt_logo.dart';

class SamanattBrandLogo extends StatelessWidget {
  final double height;
  final bool lightText;

  const SamanattBrandLogo({super.key, this.height = 24, this.lightText = true});

  @override
  Widget build(BuildContext context) {
    final titleColor = lightText ? AppColors.white : AppColors.tealProfond;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SamanattLogo(
          width:
              height *
              (AppSizes.authHeaderLogoWidth / AppSizes.authHeaderLogoHeight),
          height: height,
          circleSize:
              height *
              (AppSizes.authHeaderLogoCircleSize /
                  AppSizes.authHeaderLogoHeight),
        ),
        const SizedBox(width: AppSizes.paddingXS),
        Text.rich(
          TextSpan(
            style: TextStyle(
              fontSize: height * AppSizes.brandLogoTextHeightFactor,
              fontWeight: FontWeight.w800,
            ),
            children: [
              TextSpan(
                text: 'Sama',
                style: TextStyle(color: titleColor),
              ),
              const TextSpan(
                text: 'Natt',
                style: TextStyle(color: AppColors.orSoleil),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
