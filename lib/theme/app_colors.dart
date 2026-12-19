import 'package:flutter/material.dart';

class AppColors {
  // Palette officielle "Teranga" extraite de la maquette
  static const Color tealTeranga = Color(0xFF0E6B5C); // Couleur principale
  static const Color tealProfond = Color(0xFF07413A); // Bannières, contraste
  static const Color orSoleil = Color(
    0xFFE8A33D,
  ); // Cagnotte, bénéficiaire, FAB
  static const Color orSoleilBg = Color(0xFFFEF6E7); // Fond badge bénéficiaire
  static const Color terreCuite = Color(0xFFC0492F); // Retards, alertes
  static const Color terreCuiteBg = Color(0xFFFBEAE6); // Fond badge retard

  // Statuts complémentaires
  static const Color success = Color(0xFF15803D); // Payé, À jour
  static const Color successBg = Color(0xFFE8F5EE);
  static const Color neutralBg = Color(0xFFF1F0EC); // En attente, Terminée

  // Fonds & Textes (Mode Clair)
  static const Color creamBg = Color(0xFFF5F3EE); // Fond général crème sable
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color borderLight = Color(0xFFE6E3DC);
  static const Color segmentInactive = Color(0xFFE2DFD7);
  static const Color textDark = Color(0xFF182220);
  static const Color textMuted = Color(0xFF64706D);

  // Fonds & Textes (Mode Sombre)
  static const Color darkBg = Color(0xFF0B1412);
  static const Color darkCard = Color(0xFF14221F);

  // Neutres communs (utilisés en clair/sombre)
  static const Color white = Color(0xFFFFFFFF);
  static const Color avatarBackground = white;
  static const Color avatarBorder = orSoleil;
  static const Color avatarText = tealProfond;
  static const Color white70 = Color(0xB3FFFFFF);
  static const Color white18 = Color(0x2EFFFFFF);
  static const Color white14 = Color(0x24FFFFFF);
  static const Color white12 = Color(0x1FFFFFFF);
  static const Color white08 = Color(0x14FFFFFF);
  static const Color white06 = Color(0x0FFFFFFF);
  static const Color authHeaderCircleBorder = Color(0x66E8A33D);
  static const Color transparent = Color(0x00000000);
  static const Color tealTerangaDisabled = Color(0xB30E6B5C);
  static const Color terreCuiteBorder = Color(0x59C0492F);

  // Authentification (maquette connexion / inscription)
  static const Color authInputBg = Color(0xFFF7F8F7);
  static const Color authBorder = Color(0xFFDCE3E1);
  static const Color authPrefixBg = Color(0xFFE8F1EF);
  static const Color authGoogleText = Color(0xFF334441);
  static const Color authErrorText = Color(0xFFB3261E);
  static const Color authPasswordFaible = Color(0xFFC0492F);
  static const Color authPasswordMoyen = Color(0xFFE8A33D);
  static const Color authPasswordFort = Color(0xFF15803D);

  // Logo Google (couleurs officielles)
  static const Color googleBlue = Color(0xFF4285F4);
  static const Color googleRed = Color(0xFFEA4335);
  static const Color googleYellow = Color(0xFFFBBC05);
  static const Color googleGreen = Color(0xFF34A853);

  // Avatars cotisations
  static const List<Color> avatarBgColors = [
    Color(0xFFE2F1EC),
    Color(0xFFFEF3D6),
    Color(0xFFFCE7E4),
    Color(0xFFE3EEF9),
    Color(0xFFEDE7F6),
    Color(0xFFE8F5E9),
  ];
  static const List<Color> avatarTextColors = [
    tealTeranga,
    Color(0xFFB4781A),
    terreCuite,
    Color(0xFF2563EB),
    Color(0xFF6D28D9),
    success,
  ];

  // Segments de la roue de tirage
  static const List<Color> rouletteColors = [
    tealTeranga,
    orSoleil,
    tealProfond,
    terreCuite,
    Color(0xFF2B8A78),
    Color(0xFFD98A2B),
  ];
}
