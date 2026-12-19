import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';

class SectionDivider extends StatelessWidget {
  final String label;

  const SectionDivider({super.key, this.label = 'ou'});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lineColor = isDark ? AppColors.white12 : AppColors.authBorder;
    return Row(
      children: [
        Expanded(
          child: Container(
            height: AppSizes.authDividerHeight,
            color: lineColor,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingM),
          child: Text(
            label,
            style: TextStyle(
              fontSize: AppSizes.fontSmall,
              color: isDark ? AppColors.white70 : AppColors.textMuted,
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: AppSizes.authDividerHeight,
            color: lineColor,
          ),
        ),
      ],
    );
  }
}
