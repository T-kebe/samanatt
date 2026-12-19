import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import '../common/phone_input_field.dart';
import '../common/samanatt_primary_button.dart';

class ProfilePhoneForm extends StatefulWidget {
  final bool isDarkMode;
  final bool isLoading;
  final Future<void> Function(String telephone) onSubmit;
  final VoidCallback onCancel;

  const ProfilePhoneForm({
    super.key,
    required this.isDarkMode,
    required this.isLoading,
    required this.onSubmit,
    required this.onCancel,
  });

  @override
  State<ProfilePhoneForm> createState() => _ProfilePhoneFormState();
}

class _ProfilePhoneFormState extends State<ProfilePhoneForm> {
  final _formKey = GlobalKey<FormState>();
  final _phoneFieldKey = GlobalKey<PhoneInputFieldState>();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Saisissez un numéro de téléphone.';
    }
    final normalizedNumber =
        _phoneFieldKey.currentState?.normalizedNumber ?? '';
    if (!RegExp(r'^\+[1-9]\d{6,14}$').hasMatch(normalizedNumber)) {
      return 'Vérifiez le numéro et l’indicatif sélectionné.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final phoneField = _phoneFieldKey.currentState;
    if (phoneField == null) {
      return;
    }
    await widget.onSubmit(phoneField.normalizedNumber);
  }

  @override
  Widget build(BuildContext context) {
    final primaryText = widget.isDarkMode
        ? AppColors.white
        : AppColors.textDark;

    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        color: widget.isDarkMode ? AppColors.darkCard : AppColors.cardLight,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        border: Border.all(
          color: widget.isDarkMode ? AppColors.white12 : AppColors.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Votre numéro de téléphone',
            style: TextStyle(
              color: primaryText,
              fontSize: AppSizes.fontSubtitle,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSizes.paddingXS),
          const Text(
            'Choisissez votre indicatif international puis saisissez votre numéro.',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: AppSizes.fontSmall,
            ),
          ),
          const SizedBox(height: AppSizes.paddingM),
          Form(
            key: _formKey,
            child: PhoneInputField(
              key: _phoneFieldKey,
              controller: _phoneController,
              validator: _validatePhone,
            ),
          ),
          const SizedBox(height: AppSizes.paddingM),
          SamanattPrimaryButton(
            label: 'Enregistrer mon numéro',
            trailingIcon: LucideIcons.check,
            isLoading: widget.isLoading,
            onPressed: _submit,
          ),
          Align(
            alignment: Alignment.center,
            child: TextButton(
              onPressed: widget.isLoading ? null : widget.onCancel,
              child: const Text('Annuler'),
            ),
          ),
        ],
      ),
    );
  }
}
