import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';

class PasswordInputField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final String? Function(String?)? validator;
  final TextInputAction textInputAction;
  final Widget? validSuffix;

  const PasswordInputField({
    super.key,
    required this.controller,
    required this.label,
    this.hint = '••••••••',
    this.validator,
    this.textInputAction = TextInputAction.next,
    this.validSuffix,
  });

  @override
  State<PasswordInputField> createState() => _PasswordInputFieldState();
}

class _PasswordInputFieldState extends State<PasswordInputField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fillColor = isDark ? AppColors.darkCard : AppColors.white;
    final borderColor = isDark ? AppColors.white12 : AppColors.borderLight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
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
            controller: widget.controller,
            obscureText: _obscure,
            textInputAction: widget.textInputAction,
            validator: widget.validator,
            style: TextStyle(
              fontSize: AppSizes.fontBody,
              color: isDark ? AppColors.white : AppColors.textDark,
            ),
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: const TextStyle(color: AppColors.textMuted),
              filled: true,
              fillColor: fillColor,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSizes.paddingL,
              ),
              prefixIcon: const Icon(
                LucideIcons.lock,
                color: AppColors.tealTeranga,
                size: AppSizes.iconM,
              ),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.validSuffix != null) widget.validSuffix!,
                  IconButton(
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(
                      _obscure ? LucideIcons.eyeOff : LucideIcons.eye,
                      color: AppColors.textMuted,
                      size: AppSizes.iconM,
                    ),
                  ),
                ],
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
