import 'package:flutter/material.dart';

import '../../theme/app_sizes.dart';

class GoogleLogoIcon extends StatelessWidget {
  final double size;

  const GoogleLogoIcon({super.key, this.size = AppSizes.googleLogoSize});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/google_g_logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}
