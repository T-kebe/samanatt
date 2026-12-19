import 'package:flutter/material.dart';

import '../../theme/app_sizes.dart';
import '../common/auth_intro.dart';
import '../common/phone_input_field.dart';
import '../common/password_input_field.dart';
import 'auth_error_banner.dart';
import 'login_options_row.dart';

class LoginFields extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final GlobalKey<PhoneInputFieldState> phoneFieldKey;
  final TextEditingController phoneController;
  final TextEditingController passwordController;
  final String? errorMessage;
  final VoidCallback onForgotPassword;

  const LoginFields({
    super.key,
    required this.formKey,
    required this.phoneFieldKey,
    required this.phoneController,
    required this.passwordController,
    required this.errorMessage,
    required this.onForgotPassword,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AuthIntro(
            title: 'Bon retour 👋',
            subtitle: 'Connectez-vous avec votre numéro de téléphone.',
          ),
          const SizedBox(height: AppSizes.paddingXL),
          PhoneInputField(
            key: phoneFieldKey,
            controller: phoneController,
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Le numéro de téléphone est obligatoire'
                : null,
          ),
          const SizedBox(height: AppSizes.paddingL),
          PasswordInputField(
            controller: passwordController,
            label: 'Mot de passe',
            textInputAction: TextInputAction.done,
            validator: (v) => (v == null || v.isEmpty)
                ? 'Le mot de passe est obligatoire'
                : null,
          ),
          const SizedBox(height: AppSizes.paddingS),
          LoginOptionsRow(onForgotPassword: onForgotPassword),
          if (errorMessage != null) ...[
            const SizedBox(height: AppSizes.paddingM),
            AuthErrorBanner(message: errorMessage!),
          ],
        ],
      ),
    );
  }
}
