import 'package:flutter/material.dart';

class AppColors {
  // Palette officielle "Teranga" extraite de la maquette
  static const Color tealTeranga = Color(0xFF0E6B5C);   // Couleur principale
  static const Color tealProfond = Color(0xFF07413A);   // Bannières, contraste
  static const Color orSoleil = Color(0xFFE8A33D);      // Cagnotte, bénéficiaire, FAB
  static const Color orSoleilBg = Color(0xFFFEF6E7);    // Fond badge bénéficiaire
  static const Color terreCuite = Color(0xFFC0492F);    // Retards, alertes
  static const Color terreCuiteBg = Color(0xFFFBEAE6);  // Fond badge retard

  // Statuts complémentaires
  static const Color success = Color(0xFF15803D);       // Payé, À jour
  static const Color successBg = Color(0xFFE8F5EE);
  static const Color neutralBg = Color(0xFFF1F0EC);     // En attente, Terminée

  // Fonds & Textes (Mode Clair)
  static const Color creamBg = Color(0xFFF5F3EE);       // Fond général crème sable
  static const Color cardLight = Colors.white;
  static const Color borderLight = Color(0xFFE6E3DC);
  static const Color segmentInactive = Color(0xFFE2DFD7);
  static const Color textDark = Color(0xFF182220);
  static const Color textMuted = Color(0xFF64706D);

  // Fonds & Textes (Mode Sombre)
  static const Color darkBg = Color(0xFF0B1412);
  static const Color darkCard = Color(0xFF14221F);
}
