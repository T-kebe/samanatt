import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../providers/tontine_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import '../widgets/auth/auth_header.dart';
import '../widgets/auth/google_logo_icon.dart';
import '../widgets/auth/login_fields.dart';
import '../widgets/common/auth_footer_link.dart';
import '../widgets/common/outlined_action_button.dart';
import '../widgets/common/phone_input_field.dart';
import '../widgets/common/samanatt_primary_button.dart';
import '../widgets/common/section_divider.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneFieldKey = GlobalKey<PhoneInputFieldState>();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  String _normalizePhone(String value) => value.replaceAll(RegExp(r'\s+'), '');

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final provider = context.read<TontineProvider>();
    final telephone =
        _phoneFieldKey.currentState?.normalizedNumber ??
        _normalizePhone(_phoneCtrl.text);
    final ok = await provider.login(telephone, _passwordCtrl.text);
    if (!ok || !mounted) {
      return;
    }
    if (provider.utilisateurConnecte?.id == null) {
      _notify("L'identifiant de l'utilisateur est absent.");
      return;
    }
    Navigator.of(context).pushNamedAndRemoveUntil('/home', (route) => false);
  }

  Future<void> _submitGoogle() async {
    final provider = context.read<TontineProvider>();
    final ok = await provider.loginWithGoogle();
    if (!mounted) {
      return;
    }
    if (!ok) {
      final errorMessage = provider.errorMessage;
      if (errorMessage != null) {
        _notify(errorMessage, color: AppColors.terreCuite);
      }
      return;
    }
    if (provider.utilisateurConnecte?.id == null) {
      _notify(
        "L'identifiant de l'utilisateur est absent.",
        color: AppColors.terreCuite,
      );
      return;
    }
    Navigator.of(context).pushNamedAndRemoveUntil('/home', (route) => false);
  }

  void _notify(String message, {Color color = AppColors.tealTeranga}) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }

  void _openRegister() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TontineProvider>();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: provider.isDarkMode
            ? AppColors.darkBg
            : AppColors.creamBg,
        body: SafeArea(
          bottom: true,
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: AppSizes.paddingXL),
            child: Column(
              children: [
                AuthHeader(
                  isDarkMode: provider.isDarkMode,
                  onToggleTheme: provider.toggleTheme,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.paddingL,
                    AppSizes.paddingXL,
                    AppSizes.paddingL,
                    AppSizes.paddingXXL,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppSizes.authMaxWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        LoginFields(
                          formKey: _formKey,
                          phoneFieldKey: _phoneFieldKey,
                          phoneController: _phoneCtrl,
                          passwordController: _passwordCtrl,
                          errorMessage: provider.errorMessage,
                          onForgotPassword: () => _notify(
                            'Récupération de mot de passe bientôt disponible.',
                          ),
                        ),
                        const SizedBox(height: AppSizes.paddingL),
                        SamanattPrimaryButton(
                          label: 'Se connecter',
                          trailingIcon: LucideIcons.arrowRight,
                          isLoading: provider.isLoading,
                          onPressed: _submit,
                        ),
                        const SizedBox(height: AppSizes.paddingL),
                        const SectionDivider(),
                        const SizedBox(height: AppSizes.paddingL),
                        OutlinedActionButton(
                          label: 'Continuer avec Google',
                          icon: const GoogleLogoIcon(),
                          onPressed: provider.isLoading ? null : _submitGoogle,
                        ),
                        AuthFooterLink(
                          prompt: 'Pas encore de compte ?',
                          action: 'Créer un compte',
                          onTap: _openRegister,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
