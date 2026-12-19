import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../providers/tontine_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import '../widgets/auth/register_fields.dart';
import '../widgets/auth/register_progress_header.dart';
import '../widgets/common/auth_footer_link.dart';
import '../widgets/common/auth_intro.dart';
import '../widgets/common/phone_input_field.dart';
import '../widgets/common/samanatt_primary_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneFieldKey = GlobalKey<PhoneInputFieldState>();
  final _nomCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _termsAccepted = false;

  @override
  void dispose() {
    _nomCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  String _normalizePhone(String value) => value.replaceAll(RegExp(r'\s+'), '');

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (!_termsAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Vous devez accepter les conditions d'utilisation."),
          backgroundColor: AppColors.tealTeranga,
        ),
      );
      return;
    }
    final provider = context.read<TontineProvider>();
    final telephone =
        _phoneFieldKey.currentState?.normalizedNumber ??
        _normalizePhone(_phoneCtrl.text);
    final ok = await provider.register(
      nomComplet: _nomCtrl.text.trim(),
      telephone: telephone,
      motDePasse: _passwordCtrl.text,
    );
    if (!ok || !mounted) {
      return;
    }

    final currentUser = provider.utilisateurConnecte;
    final navigator = Navigator.of(context);
    if (currentUser != null) {
      navigator.popUntil((route) => route.isFirst);
      navigator.pushReplacementNamed('/home');
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    navigator.pop();
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Compte créé avec succès'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TontineProvider>();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: provider.isDarkMode
            ? Brightness.light
            : Brightness.dark,
        statusBarBrightness: provider.isDarkMode
            ? Brightness.dark
            : Brightness.light,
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
                RegisterProgressHeader(
                  isDarkMode: provider.isDarkMode,
                  onBack: () => Navigator.pop(context),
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
                        const AuthIntro(
                          title: 'Créer votre compte',
                          subtitle: 'Rejoignez vos tontines et suivez chaque cotisation en toute transparence.',
                        ),
                        const SizedBox(height: AppSizes.paddingXL),
                        RegisterFields(
                          formKey: _formKey,
                          phoneFieldKey: _phoneFieldKey,
                          nomController: _nomCtrl,
                          phoneController: _phoneCtrl,
                          passwordController: _passwordCtrl,
                          confirmationController: _confirmCtrl,
                          termsAccepted: _termsAccepted,
                          onTermsChanged: (value) =>
                              setState(() => _termsAccepted = value ?? false),
                          errorMessage: provider.errorMessage,
                        ),
                        const SizedBox(height: AppSizes.paddingXL),
                        SamanattPrimaryButton(
                          label: 'Créer mon compte',
                          trailingIcon: LucideIcons.arrowRight,
                          isLoading: provider.isLoading,
                          onPressed: _submit,
                        ),
                        AuthFooterLink(
                          prompt: 'Déjà inscrit ?',
                          action: 'Se connecter',
                          onTap: () => Navigator.pop(context),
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
