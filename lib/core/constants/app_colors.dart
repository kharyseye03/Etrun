import 'dart:ui';

/// Palette « lime adouci » (à valider avec l'équipe) : navy ardoise,
/// Cloud White et un lime moins fluo.
///
/// Thème clair : fond blanc, boutons navy à texte blanc. Le lime reste
/// rare : bouton d'action principal, état actif, chiffre clé. Il n'est
/// jamais du texte sur fond clair : seulement en aplat ou posé sur du navy.
/// Les nuances de navy et de gris ci-dessous en sont dérivées.
abstract final class AppColors {
  // ── Couleurs brutes, identiques en mode clair et sombre ─
  /// Navy ardoise, pour les écrans photo (onboarding).
  static const Color navy = Color(0xFF1F3B53);

  /// Cloud White, pour le texte posé sur une photo ou sur [navy].
  static const Color cloud = Color(0xFFF7FAFC);

  // ── Marque ─────────────────────────────────────────────
  /// Boutons prioritaires, Pass QR, éléments actifs.
  static const Color primary = navy;

  /// Texte et icônes posés sur [primary] : blanc, pour garder le lime rare.
  static const Color onPrimary = cloud;

  /// L'accent en texte, icône ou trait sur fond clair.
  static const Color primaryText = navy;

  /// Lime adouci — aplats et touches, jamais en texte sur fond clair.
  static const Color accent = Color(0xFFC5EE5A);

  /// Texte et icônes posés sur [accent].
  static const Color onAccent = navy;

  /// Teintes très pâles de [navy] et [accent], pour les tuiles d'icônes.
  static const Color navyTint = Color(0xFFE6ECF1);
  static const Color accentTint = Color(0xFFF0F9DC);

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
