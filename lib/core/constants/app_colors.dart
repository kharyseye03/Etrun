import 'dart:ui';

/// Palette validée par l'équipe : Midnight Navy, Cloud White, Electric Lime.
///
/// Thème clair : fond blanc, boutons navy, lime pour le texte des boutons
/// et quelques touches. Le lime n'est jamais du texte sur fond clair
/// (1,2:1, invisible) : seulement en aplat ou posé sur du navy.
/// Les nuances de navy et de gris ci-dessous en sont dérivées.
abstract final class AppColors {
  // ── Couleurs brutes, identiques en mode clair et sombre ─
  /// Midnight Navy, pour les écrans photo (onboarding).
  static const Color navy = Color(0xFF102C40);

  /// Cloud White, pour le texte posé sur une photo ou sur [navy].
  static const Color cloud = Color(0xFFF7FAFC);

  // ── Marque ─────────────────────────────────────────────
  /// Boutons prioritaires, Pass QR, éléments actifs.
  static const Color primary = navy;

  /// Texte et icônes posés sur [primary] : le lime, pour la profondeur.
  static const Color onPrimary = accent;

  /// L'accent en texte, icône ou trait sur fond clair.
  static const Color primaryText = navy;

  /// Electric Lime — aplats et touches, jamais en texte sur fond clair.
  static const Color accent = Color(0xFFDBFF00);

  /// Texte et icônes posés sur [accent].
  static const Color onAccent = navy;

  /// Teintes très pâles de [navy] et [accent], pour les tuiles d'icônes.
  static const Color navyTint = Color(0xFFE4EAF0);
  static const Color accentTint = Color(0xFFEFFFB8);

  /// Effort, calories, compte à rebours, annulation.
  static const Color secondary = navy;

  // ── Surfaces ───────────────────────────────────────────
  /// Blanc pur : Cloud White paraissait gris à côté des champs blancs.
  static const Color background = Color(0xFFFFFFFF);

  /// Champs de saisie, conteneurs secondaires.
  static const Color surfaceSunken = Color(0xFFEEF2F6);

  /// Cartes de cours, fiches de séance, blocs de contenu.
  static const Color surface = Color(0xFFFFFFFF);

  /// Bottom sheets et dialogues.
  static const Color surfaceRaised = Color(0xFFFFFFFF);

  /// Filet de 1 pt autour des cartes.
  static const Color border = Color(0xFFDCE3EA);

  /// Séparateur supérieur des tiroirs et modales.
  static const Color borderRaised = Color(0xFFC9D3DC);

  // ── Texte ──────────────────────────────────────────────
  static const Color textPrimary = navy;
  static const Color textSecondary = Color(0xFF4A6275);
  static const Color textHint = Color(0xFF8597A6);

  // ── Statuts métier (fond du badge / texte et icône) ────
  static const Color successBg = Color(0xFFDCFCE7);
  static const Color success = Color(0xFF15803D);
  static const Color warningBg = Color(0xFFFEF3C7);
  static const Color warning = Color(0xFFB45309);
  static const Color errorBg = Color(0xFFFEE2E2);
  static const Color error = Color(0xFFB91C1C);
  static const Color infoBg = Color(0xFFE0F2FE);
  static const Color info = Color(0xFF0369A1);
}
