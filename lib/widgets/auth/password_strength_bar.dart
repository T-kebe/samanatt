import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';

class PasswordStrengthBar extends StatelessWidget {
  final String password;

  const PasswordStrengthBar({super.key, required this.password});

  int get _score {
    if (password.isEmpty) return 0;
    var score = 1;
    if (password.length >= 8) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[A-Z]').hasMatch(password) ||
        RegExp(r'[^A-Za-z0-9]').hasMatch(password)) {
      score++;
    }
    return score > 4 ? 4 : score;
  }

  Color get _color {
    if (_score <= 1) return AppColors.authPasswordFaible;
    if (_score <= 2) return AppColors.authPasswordMoyen;
    return AppColors.authPasswordFort;
  }

  String get _label {
    if (password.isEmpty) return '8 caractères minimum';
    if (_score <= 1) return 'Mot de passe faible · 8 caractères minimum';
    if (_score <= 2) return 'Mot de passe moyen · 8 caractères minimum';
    return 'Mot de passe solide · 8 caractères minimum';
  }

  @override
  Widget build(BuildContext context) {
    final segments = AppSizes.authStrengthSegments.toInt();
    final score = _score;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(segments, (index) {
            return Expanded(
              child: Container(
                height: AppSizes.progressSegmentHeight,
                margin: EdgeInsets.only(
                  right: index == segments - 1 ? 0 : AppSizes.paddingXS,
                ),
                decoration: BoxDecoration(
                  color: index < score ? _color : AppColors.segmentInactive,
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: AppSizes.paddingXS),
        Text(
          _label,
          style: TextStyle(
            fontSize: AppSizes.fontCaption,
            color: _color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
