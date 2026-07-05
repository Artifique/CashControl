import 'package:flutter/material.dart';

class AppColors {
  // Thème Sombre Premium
  static const Color darkBackground = Color(0xff0B0F19);
  static const Color darkCard = Color(0xff161C2A);
  static const Color darkSurface = Color(0xff1E293B);
  static const Color darkBorder = Color(0xff334155);

  // Thème Clair Élégant
  static const Color lightBackground = Color(0xffF8FAFC);
  static const Color lightCard = Color(0xffFFFFFF);
  static const Color lightSurface = Color(0xffE2E8F0);
  static const Color lightBorder = Color(0xffCBD5E1);

  // Couleurs de la charte
  static const Color primary = Color(0xff6366F1); // Indigo
  static const Color primaryGlow = Color(0x306366F1);
  static const Color accent = Color(0xff8B5CF6); // Violet
  static const Color income = Color(0xff10B981); // Vert émeraude
  static const Color expense = Color(0xffEF4444); // Rouge corail
  static const Color warning = Color(0xffF59E0B); // Ambre
  static const Color textPrimaryDark = Color(0xffF1F5F9);
  static const Color textSecondaryDark = Color(0xff94A3B8);
  static const Color textPrimaryLight = Color(0xff0F172A);
  static const Color textSecondaryLight = Color(0xff64748B);

  // Dégradés
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, accent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient incomeGradient = LinearGradient(
    colors: [Color(0xff34D399), income],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient expenseGradient = LinearGradient(
    colors: [Color(0xffF87171), expense],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
