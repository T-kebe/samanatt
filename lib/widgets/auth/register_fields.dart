import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import '../common/phone_input_field.dart';
import '../common/password_input_field.dart';
import '../common/samanatt_text_field.dart';
import 'auth_error_banner.dart';
import 'password_strength_bar.dart';
import 'terms_checkbox.dart';

class RegisterFields extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final GlobalKey<PhoneInputFieldState> phoneFieldKey;
  final TextEditingController nomController;
  final TextEditingController phoneController;
  final TextEditingController passwordController;
  final TextEditingController confirmationController;
  final bool termsAccepted;
  final ValueChanged<bool?> onTermsChanged;
  final String? errorMessage;

  const RegisterFields({
    super.key,
    required this.formKey,
    required this.phoneFieldKey,
    required this.nomController,
    required this.phoneController,
    required this.passwordController,
    required this.confirmationController,
    required this.termsAccepted,
    required this.onTermsChanged,
    required this.errorMessage,
  });

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le mot de passe est obligatoire';
    }
    if (value.length < 8) {
      return '8 caractères minimum';
    }
    return null;
  }

  String? _validateConfirmation(String? value) {
    if (value == null || value.isEmpty) {
      return 'Confirmez votre mot de passe';
    }
    if (value != passwordController.text) {
      return 'Les mots de passe ne correspondent pas';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SamanattTextField(
            controller: nomController,
            label: 'Nom complet',
            hint: 'Awa Diop',
            icon: LucideIcons.user,
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Le nom complet est obligatoire'
                : null,
          ),
          const SizedBox(height: AppSizes.authFormSpacing),
          PhoneInputField(
            key: phoneFieldKey,
            controller: phoneController,
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Le numéro de téléphone est obligatoire'
                : null,
          ),
          const SizedBox(height: AppSizes.authFormSpacing),
          PasswordInputField(
            controller: passwordController,
            label: 'Mot de passe',
            validator: _validatePassword,
          ),
          const SizedBox(height: AppSizes.paddingXS),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: passwordController,
            builder: (_, value, _) => PasswordStrengthBar(password: value.text),
          ),
          const SizedBox(height: AppSizes.authFormSpacing),
          PasswordInputField(
            controller: confirmationController,
            label: 'Confirmer le mot de passe',
            textInputAction: TextInputAction.done,
            validator: _validateConfirmation,
            validSuffix: ValueListenableBuilder<TextEditingValue>(
              valueListenable: confirmationController,
              builder: (_, value, _) =>
                  value.text.isNotEmpty && value.text == passwordController.text
                  ? const Icon(
                      LucideIcons.check,
                      color: AppColors.success,
                      size: AppSizes.iconM,
                    )
                  : const SizedBox.shrink(),
            ),
          ),
          const SizedBox(height: AppSizes.authFormSpacing),
          TermsCheckbox(value: termsAccepted, onChanged: onTermsChanged),
          if (errorMessage != null) ...[
            const SizedBox(height: AppSizes.paddingM),
            AuthErrorBanner(message: errorMessage!),
          ],
        ],
      ),
    );
  }
}
