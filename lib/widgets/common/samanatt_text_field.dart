import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';

class SamanattTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool obscureText;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final String? Function(String?)? validator;
  final Widget? suffixIcon;

  const SamanattTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    this.icon = LucideIcons.user,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.validator,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fillColor = isDark ? AppColors.darkCard : AppColors.white;
    final borderColor = isDark ? AppColors.white12 : AppColors.borderLight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: AppSizes.fontSmall,
          ),
        ),
        const SizedBox(height: AppSizes.paddingXS),
        Container(
          constraints: const BoxConstraints(
            minHeight: AppSizes.authFieldHeight,
          ),
          child: TextFormField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            validator: validator,
            style: TextStyle(
              fontSize: AppSizes.fontBody,
              color: isDark ? AppColors.white : AppColors.textDark,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: AppColors.textMuted),
              prefixIcon: Icon(
                icon,
                color: AppColors.tealTeranga,
                size: AppSizes.iconM,
              ),
              suffixIcon: suffixIcon,
              filled: true,
              fillColor: fillColor,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSizes.paddingL,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusM),
                borderSide: BorderSide(
                  color: borderColor,
                  width: AppSizes.authInputBorderWidth,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusM),
                borderSide: const BorderSide(
                  color: AppColors.tealProfond,
                  width: AppSizes.authFocusedBorderWidth,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusM),
                borderSide: const BorderSide(
                  color: AppColors.authErrorText,
                  width: AppSizes.authInputBorderWidth,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusM),
                borderSide: const BorderSide(
                  color: AppColors.authErrorText,
                  width: AppSizes.authFocusedBorderWidth,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
