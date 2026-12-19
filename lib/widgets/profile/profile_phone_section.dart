import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import 'profile_phone_form.dart';

class ProfilePhoneSection extends StatefulWidget {
  final String telephone;
  final bool canEdit;
  final bool isDarkMode;
  final bool isLoading;
  final Future<String?> Function(String telephone) onSubmit;

  const ProfilePhoneSection({
    super.key,
    required this.telephone,
    required this.canEdit,
    required this.isDarkMode,
    required this.isLoading,
    required this.onSubmit,
  });

  @override
  State<ProfilePhoneSection> createState() => _ProfilePhoneSectionState();
}

class _ProfilePhoneSectionState extends State<ProfilePhoneSection> {
  late bool _isEditing;

  bool get _requiresPhone {
    final telephone = widget.telephone.trim().toUpperCase();
    return telephone.isEmpty || telephone.startsWith('GOOGLE_');
  }

  @override
  void initState() {
    super.initState();
    _isEditing = _requiresPhone && widget.canEdit;
  }

  Future<void> _submit(String telephone) async {
    final error = await widget.onSubmit(telephone);
    if (!mounted) {
      return;
    }
    final saved = error == null;
    if (saved) {
      setState(() => _isEditing = false);
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error ?? 'Numéro de téléphone enregistré.'),
        backgroundColor: saved ? AppColors.success : AppColors.terreCuite,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isEditing && widget.canEdit) {
      return ProfilePhoneForm(
        isDarkMode: widget.isDarkMode,
        isLoading: widget.isLoading,
        onSubmit: _submit,
        onCancel: () => setState(() => _isEditing = false),
      );
    }

    if (!widget.canEdit) {
      return const SizedBox.shrink();
    }

    return Align(
      alignment: Alignment.centerRight,
      child: TextButton.icon(
        onPressed: () => setState(() => _isEditing = true),
        icon: const Icon(LucideIcons.edit, size: AppSizes.iconS),
        label: Text(
          _requiresPhone ? 'Compléter mon numéro' : 'Modifier mon numéro',
          style: const TextStyle(fontSize: AppSizes.fontSmall),
        ),
      ),
    );
  }
}
