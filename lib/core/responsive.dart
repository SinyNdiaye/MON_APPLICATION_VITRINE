import 'package:flutter/material.dart';
import 'constants.dart';

/// Classe utilitaire pour gérer la responsivité de l'application
class Responsive {
  /// Vérifie si l'écran est en mode mobile
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < AppBreakpoints.mobile;
  }

  /// Vérifie si l'écran est en mode tablette
  static bool isTablet(BuildContext context) {
    return MediaQuery.of(context).size.width >= AppBreakpoints.mobile &&
        MediaQuery.of(context).size.width < AppBreakpoints.tablet;
  }

  /// Vérifie si l'écran est en mode desktop
  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= AppBreakpoints.tablet;
  }

  /// Retourne une valeur en fonction de la taille de l'écran
  static T responsiveValue<T>({
    required BuildContext context,
    required T mobile,
    required T tablet,
    required T desktop,
  }) {
    if (isDesktop(context)) return desktop;
    if (isTablet(context)) return tablet;
    return mobile;
  }

  /// Retourne une valeur simplifiée (mobile ou desktop)
  static T responsiveValueSimple<T>({
    required BuildContext context,
    required T mobile,
    required T desktop,
  }) {
    return isMobile(context) ? mobile : desktop;
  }

  /// Retourne le nombre de colonnes pour une grille responsive
  static int getGridColumns(BuildContext context) {
    if (isDesktop(context)) return 4;
    if (isTablet(context)) return 2;
    return 1;
  }

  /// Retourne l'espacement horizontal responsive
  static double getHorizontalPadding(BuildContext context) {
    if (isDesktop(context)) return AppSpacing.xxxl;
    if (isTablet(context)) return AppSpacing.xl;
    return AppSpacing.medium;
  }

  /// Retourne l'espacement vertical responsive
  static double getVerticalPadding(BuildContext context) {
    if (isDesktop(context)) return AppSpacing.xxl;
    if (isTablet(context)) return AppSpacing.xl;
    return AppSpacing.large;
  }

  /// Retourne la taille de police responsive
  static double getFontSize(BuildContext context, {
    required double mobile,
    required double desktop,
  }) {
    return isMobile(context) ? mobile : desktop;
  }

  /// Retourne la largeur maximale du contenu
  static double getMaxContentWidth(BuildContext context) {
    return responsiveValue(
      context: context,
      mobile: double.infinity,
      tablet: 800,
      desktop: 1200,
    );
  }

  /// Widget responsive qui adapte son contenu selon la taille d'écran
  static Widget responsive({
    required BuildContext context,
    required Widget mobile,
    Widget? tablet,
    required Widget desktop,
  }) {
    if (isDesktop(context)) return desktop;
    if (isTablet(context)) return tablet ?? desktop;
    return mobile;
  }

  /// Retourne le ratio d'aspect pour les cartes
  static double getCardAspectRatio(BuildContext context) {
    return responsiveValue(
      context: context,
      mobile: 1.2,
      tablet: 1.3,
      desktop: 1.4,
    );
  }

  /// Retourne l'espacement entre les éléments d'une grille
  static double getGridSpacing(BuildContext context) {
    return responsiveValue(
      context: context,
      mobile: AppSpacing.medium,
      tablet: AppSpacing.large,
      desktop: AppSpacing.xl,
    );
  }
}

/// Extension pour faciliter l'utilisation des méthodes responsive
extension ResponsiveExtension on BuildContext {
  bool get isMobile => Responsive.isMobile(this);
  bool get isTablet => Responsive.isTablet(this);
  bool get isDesktop => Responsive.isDesktop(this);
  
  T responsiveValue<T>({
    required T mobile,
    required T tablet,
    required T desktop,
  }) {
    return Responsive.responsiveValue(
      context: this,
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
    );
  }
  
  double get horizontalPadding => Responsive.getHorizontalPadding(this);
  double get verticalPadding => Responsive.getVerticalPadding(this);
  double get responsivePadding => Responsive.getHorizontalPadding(this);
  int get gridColumns => Responsive.getGridColumns(this);
  double get maxContentWidth => Responsive.getMaxContentWidth(this);
}