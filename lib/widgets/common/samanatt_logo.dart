import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';

class SamanattLogo extends StatelessWidget {
  final double width;
  final double height;
  final double circleSize;

  const SamanattLogo({
    super.key,
    this.width = AppSizes.logoBoxSize,
    this.height = AppSizes.logoBoxSize,
    this.circleSize = AppSizes.logoCircleSize,
  });

  @override
  Widget build(BuildContext context) {
    final overlap = circleSize * AppSizes.authHeaderLogoOverlapFactor;
    final symbolWidth = circleSize * 2 - overlap;
    final left = (width - symbolWidth) / 2;
    final top = (height - circleSize) / 2;

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          Positioned(
            left: left,
            top: top,
            child: Container(
              width: circleSize,
              height: circleSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.white,
                  width: AppSizes.authHeaderLogoRingStroke,
                ),
              ),
            ),
          ),
          Positioned(
            left: left + circleSize - overlap,
            top: top,
            child: Container(
              width: circleSize,
              height: circleSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.orSoleil,
                border: Border.all(
                  color: AppColors.tealProfond,
                  width: AppSizes.authHeaderLogoDiscStroke,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
