import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';

class TermsCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool?> onChanged;

  const TermsCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: AppSizes.iconL,
          height: AppSizes.iconL,
          child: Checkbox(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.tealTeranga,
            checkColor: AppColors.white,
            side: BorderSide(
              color: isDark ? AppColors.white12 : AppColors.authBorder,
            ),
          ),
        ),
        const SizedBox(width: AppSizes.paddingS),
        Expanded(
          child: GestureDetector(
            onTap: () => onChanged(!value),
            child: Text.rich(
              TextSpan(
                style: TextStyle(
                  fontSize: AppSizes.fontSmall,
                  color: isDark ? AppColors.white70 : AppColors.textMuted,
                ),
                children: const [
                  TextSpan(text: "J'accepte les "),
                  TextSpan(
                    text: "conditions d'utilisation",
                    style: TextStyle(
                      color: AppColors.tealTeranga,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextSpan(text: ' et la '),
                  TextSpan(
                    text: 'politique de confidentialité.',
                    style: TextStyle(
                      color: AppColors.tealTeranga,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
