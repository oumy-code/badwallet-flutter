import 'package:flutter/material.dart';

/// Palette de couleurs de l'application BadWallet.
class AppColors {
  AppColors._();

  /// Vert principal (type Wave / fintech africaine).
  static const Color primary = Color(0xFF0B6E4F);
  static const Color primaryDark = Color(0xFF075239);
  static const Color primaryLight = Color(0xFF12A074);

  static const Color accent = Color(0xFFFFB703);

  static const Color background = Color(0xFFF6F8FA);
  static const Color surface = Colors.white;

  static const Color textPrimary = Color(0xFF1A1D1F);
  static const Color textSecondary = Color(0xFF6F767E);

  /// Vert = entrée d'argent (dépôt / transfert reçu).
  static const Color credit = Color(0xFF1AAE6F);

  /// Rouge = sortie d'argent (retrait / transfert envoyé / paiement).
  static const Color debit = Color(0xFFE5484D);

  static const Color border = Color(0xFFE6E8EC);
}
