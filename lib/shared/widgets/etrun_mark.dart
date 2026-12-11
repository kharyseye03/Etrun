import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/constants/constants.dart';

/// Symbole Etrun : trois barres penchées, celle du milieu en accent.
/// shortcut: logo provisoire redessiné d'après l'image Google Flow
/// (Flat_vector_logo_for_Etrun), à remplacer par le logo final.
class EtrunMark extends StatelessWidget {
  const EtrunMark({
    super.key,
    this.height = 24,
    this.color = AppColors.cloud,
    this.accentColor = AppColors.accent,
    this.entry = const [1, 1, 1],
  });

  final double height;
  final Color color;
  final Color accentColor;

  /// Progression d'entrée de chaque barre (haut, milieu, bas), de 0 à 1 :
  /// les barres blanches glissent depuis la gauche, celle du milieu
  /// s'étire. Sert à l'animation du splash ; 1 partout = symbole fixe.
  final List<double> entry;

  /// Largeur / hauteur du dessin.
  static const ratio = 1.602;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(height * ratio, height),
      painter: _MarkPainter(color, accentColor, entry),
    );
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.color, this.accentColor, this.entry);

  final Color color;
  final Color accentColor;
  final List<double> entry;

  // Chaque barre : haut, bas, puis x des coins haut-gauche, haut-droit,
  // bas-droit, bas-gauche (en unités de hauteur).
  static const _bars = [
    (0.0, 0.245, 0.318, 1.602, 1.542, 0.242),
    (0.379, 0.621, 0.194, 1.187, 1.127, 0.115),
    (0.757, 1.0, 0.069, 1.293, 1.231, 0.0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    for (final (i, b) in _bars.indexed) {
      final p = entry[i];
      if (p <= 0) continue;
      final (top, bottom, tl, tr, br, bl) = b;
      final path = Path()
        ..moveTo(tl * h, top * h)
        ..lineTo(tr * h, top * h)
        ..lineTo(br * h, bottom * h)
        ..lineTo(bl * h, bottom * h)
        ..close();
      final middle = i == 1;
      final c = (middle ? accentColor : color).withValues(
        alpha: p.clamp(0.0, 1.0),
      );

      canvas.save();
      if (middle) {
        // Part un peu à gauche et s'étire depuis son bord gauche.
        final pivot = bl * h;
        canvas
          ..translate((1 - p) * -0.6 * h + pivot, 0)
          ..scale(0.2 + 0.8 * p, 1)
          ..translate(-pivot, 0);
      } else {
        canvas.translate((1 - p) * -2.8 * h, 0);
      }
      // Le trait arrondi adoucit légèrement les coins, comme sur l'image.
      canvas
        ..drawPath(path, Paint()..color = c)
        ..drawPath(
          path,
          Paint()
            ..color = c
            ..style = PaintingStyle.stroke
            ..strokeWidth = h * 0.03
            ..strokeJoin = StrokeJoin.round,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.color != color ||
      old.accentColor != accentColor ||
      !listEquals(old.entry, entry);
}
