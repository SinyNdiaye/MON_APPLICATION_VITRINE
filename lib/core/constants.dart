import 'package:flutter/material.dart';

/// Couleurs de l'application
class AppColors {
  static const primary = Color(0xFF6366F1); // Indigo moderne
  static const accent = Color(0xFF8B5CF6); // Violet
  static const secondary = Color(0xFF06B6D4); // Cyan
  static const success = Color(0xFF10B981); // Vert
  static const warning = Color(0xFFF59E0B); // Orange
  static const error = Color(0xFFEF4444); // Rouge
  
  // Backgrounds
  static const lightBackground = Color(0xFFFAFAFA);
  static const darkBackground = Color(0xFF0F172A);
  static const cardLight = Colors.white;
  static const cardDark = Color(0xFF1E293B);
  static const cardBackground = Color(0xFF1E293B);
  
  // Text colors
  static const textPrimary = Color(0xFF1E293B);
  static const textSecondary = Color(0xFF64748B);
  static const textLight = Colors.white;
  
  // Gradients
  static const primaryGradient = LinearGradient(
    colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const accentGradient = LinearGradient(
    colors: [Color(0xFF8B5CF6), Color(0xFF06B6D4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const heroGradient = LinearGradient(
    colors: [Color(0xFF6366F1), Color(0xFF06B6D4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

/// Espacements de l'application
class AppSpacing {
  static const double xs = 4.0;
  static const double small = 8.0;
  static const double medium = 16.0;
  static const double large = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
  static const double xxxl = 64.0;
}

/// Textes récurrents de l'application
class AppText {
  static const String appName = 'Startup Vitrine';
  static const String tagline = 'Créons l\'avenir de votre business';
  
  // Navigation
  static const String navHome = 'Accueil';
  static const String navAbout = 'À propos';
  static const String navServices = 'Services';
  static const String navContact = 'Contact';
  static const String navLogin = 'Connexion';
  
  // Hero section
  static const String heroTitle = 'Transformez vos idées en réalité digitale';
  static const String heroSubtitle = 'Nous créons des solutions innovantes qui propulsent votre business vers le succès. Découvrez comment notre expertise peut révolutionner votre présence numérique.';
  
  // Buttons
  static const String btnGetStarted = 'Commencer maintenant';
  static const String btnLearnMore = 'En savoir plus';
  static const String btnContact = 'Contactez-nous';
  static const String btnLogin = 'Se connecter';
  static const String btnSignup = 'S\'inscrire';
  
  // Footer
  static const String footerDescription = 'Nous créons des solutions innovantes pour transformer votre vision en réalité. Rejoignez-nous dans cette aventure technologique.';
  static const String footerCopyright = '© 2024 Startup Vitrine. Tous droits réservés.';
}

/// Constantes pour les breakpoints responsive
class AppBreakpoints {
  static const double mobile = 600;
  static const double tablet = 1100;
  static const double desktop = 1200;
}

/// Durées d'animation
class AppDurations {
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 300);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);
}

/// Rayons de bordure
class AppRadius {
  static const double small = 8.0;
  static const double medium = 12.0;
  static const double large = 16.0;
  static const double xl = 24.0;
}

/// Ombres
class AppShadows {
  static const BoxShadow small = BoxShadow(
    color: Color(0x08000000),
    blurRadius: 4,
    offset: Offset(0, 1),
  );
  
  static const BoxShadow light = BoxShadow(
    color: Color(0x0A000000),
    blurRadius: 8,
    offset: Offset(0, 2),
  );
  
  static const BoxShadow medium = BoxShadow(
    color: Color(0x14000000),
    blurRadius: 16,
    offset: Offset(0, 4),
  );
  
  static const BoxShadow heavy = BoxShadow(
    color: Color(0x1F000000),
    blurRadius: 24,
    offset: Offset(0, 8),
  );
}