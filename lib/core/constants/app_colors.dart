import 'dart:ui';

/// Palette « lime adouci » (à valider avec l'équipe) : navy ardoise,
/// Cloud White et un lime moins fluo.
///
/// Thème clair : fond blanc, boutons navy à texte blanc. Le lime reste
/// rare : bouton d'action principal, état actif, chiffre clé. Il n'est
/// jamais du texte sur fond clair : seulement en aplat ou posé sur du navy.
/// Les nuances de navy et de gris ci-dessous en sont dérivées.
///
/// shortcut: depuis le 2026-12-09, toutes les couleurs pointent sur la
/// palette Encre (sombre) pour la tester partout ; les anciennes valeurs
/// claires sont dans git, à remettre si l'équipe garde le clair.
abstract final class AppColors {
  // ── Palette « C · Encre », sombre (à l'essai : splash, inscription) ─
  static const Color ink = Color(0xFF08131D);
  static const Color inkCard = Color(0xFF112233);
  static const Color inkRaised = Color(0xFF1C3247);
  static const Color inkMuted = Color(0xFF8FA3B5);
  static const Color inkText = Color(0xFFF2F5F7);
  static const Color lime = Color(0xFFDBFF00);

  /// Rouge d'erreur assez clair pour rester lisible sur l'encre.
  static const Color inkError = Color(0xFFFF8A80);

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
  static const Color primaryText = inkText;

  /// Lime adouci — aplats et touches, jamais en texte sur fond clair.
  static const Color accent = lime;

  /// Texte et icônes posés sur [accent].
  static const Color onAccent = ink;

  /// Teintes très pâles de [navy] et [accent], pour les tuiles d'icônes.
  static const Color navyTint = inkRaised;
  static const Color accentTint = Color(0xFF253419);

  /// Effort, calories, compte à rebours, annulation.
  static const Color secondary = navy;

  // ── Surfaces ───────────────────────────────────────────
  /// Blanc pur : Cloud White paraissait gris à côté des champs blancs.
  static const Color background = ink;

  /// Champs de saisie, conteneurs secondaires.
  static const Color surfaceSunken = Color(0xFF0D1A26);

  /// Cartes de cours, fiches de séance, blocs de contenu.
  static const Color surface = inkCard;

  /// Bottom sheets et dialogues.
  static const Color surfaceRaised = inkCard;

  /// Filet de 1 pt autour des cartes.
  static const Color border = inkRaised;

  /// Séparateur supérieur des tiroirs et modales.
  static const Color borderRaised = Color(0xFF2A4560);

  // ── Texte ──────────────────────────────────────────────
  static const Color textPrimary = inkText;
  static const Color textSecondary = Color(0xFFA9B8C5);
  static const Color textHint = Color(0xFF6F8496);

  // ── Statuts métier (fond du badge / texte et icône) ────
  static const Color successBg = Color(0xFF0F2E1C);
  static const Color success = Color(0xFF4ADE80);
  static const Color warningBg = Color(0xFF33260A);
  static const Color warning = Color(0xFFFBBF24);
  static const Color errorBg = Color(0xFF3A1414);
  static const Color error = Color(0xFFF87171);
  static const Color infoBg = Color(0xFF0C2A3D);
  static const Color info = Color(0xFF38BDF8);
}
