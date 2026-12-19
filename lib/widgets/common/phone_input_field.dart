import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../models/country_dial_code.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import 'country_picker_sheet.dart';

class PhoneInputField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;
  final CountryDialCode initialCountry;

  const PhoneInputField({
    super.key,
    required this.controller,
    this.label = 'Numéro de téléphone',
    this.validator,
    this.initialCountry = defaultCountryDialCode,
  });

  @override
  PhoneInputFieldState createState() => PhoneInputFieldState();
}

class PhoneInputFieldState extends State<PhoneInputField> {
  late CountryDialCode _selectedCountry;
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _selectedCountry = widget.initialCountry;
    _focusNode.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    if (_isFocused != _focusNode.hasFocus) {
      setState(() => _isFocused = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_handleFocusChange)
      ..dispose();
    super.dispose();
  }

  CountryDialCode get selectedCountry => _selectedCountry;

  String get normalizedNumber {
    final dialDigits = _selectedCountry.dialCode.replaceAll(RegExp(r'\D'), '');
    var number = widget.controller.text.replaceAll(RegExp(r'\D'), '');
    if (number.isEmpty) {
      return '';
    }
    if (dialDigits.isNotEmpty && number.startsWith(dialDigits)) {
      number = number.substring(dialDigits.length);
    }
    return '${_selectedCountry.dialCode}$number';
  }

  Future<void> _pickCountry() async {
    final picked = await showCountryPickerSheet(
      context: context,
      selected: _selectedCountry,
    );
    if (picked != null && mounted) {
      setState(() => _selectedCountry = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fillColor = isDark ? AppColors.darkCard : AppColors.white;
    final borderColor = _isFocused
        ? AppColors.tealProfond
        : isDark
        ? AppColors.white12
        : AppColors.borderLight;
    final borderWidth = _isFocused
        ? AppSizes.authFocusedBorderWidth
        : AppSizes.authInputBorderWidth;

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
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(AppSizes.radiusM),
            border: Border.all(color: borderColor, width: borderWidth),
          ),
          child: Row(
            children: [
              InkWell(
                onTap: _pickCountry,
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(AppSizes.radiusM),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSizes.paddingL - AppSizes.paddingXS / 2,
                    vertical: AppSizes.paddingS,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _selectedCountry.isoCode,
                        style: TextStyle(
                          fontSize: AppSizes.fontBody,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? AppColors.white
                              : AppColors.tealProfond,
                        ),
                      ),
                      const SizedBox(width: AppSizes.paddingXS),
                      Text(
                        _selectedCountry.dialCode,
                        style: TextStyle(
                          fontSize: AppSizes.fontBody,
                          color: isDark
                              ? AppColors.white70
                              : AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(width: AppSizes.paddingXS),
                      Icon(
                        LucideIcons.chevronDown,
                        size: AppSizes.authCountryChevronSize,
                        color: isDark ? AppColors.white70 : AppColors.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                width: AppSizes.authPhoneSeparatorWidth,
                height: AppSizes.authPhoneSeparatorHeight,
                color: isDark ? AppColors.white12 : AppColors.borderLight,
              ),
              Expanded(
                child: TextFormField(
                  controller: widget.controller,
                  focusNode: _focusNode,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  validator: widget.validator,
                  style: TextStyle(
                    fontSize: AppSizes.fontBody,
                    color: isDark ? AppColors.white : AppColors.textDark,
                  ),
                  decoration: InputDecoration(
                    hintText: _selectedCountry.example,
                    hintStyle: const TextStyle(color: AppColors.textMuted),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.paddingM,
                      vertical: AppSizes.paddingM,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
