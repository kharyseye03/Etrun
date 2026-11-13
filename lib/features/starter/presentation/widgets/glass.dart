import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../core/constants/constants.dart';

/// Surface en verre dépoli : flou de ce qui est derrière, voile teinté et
/// filet clair. Ne rend bien que posée sur une image.
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.radius = AppDimens.radiusPill,
    this.tint = AppColors.cloud,
    this.opacity = 0.14,
  });

  final Widget child;
  final double radius;
  final Color tint;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    return ClipRRect(
      borderRadius: shape,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tint.withValues(alpha: opacity),
            borderRadius: shape,
            border: Border.all(color: AppColors.cloud.withValues(alpha: 0.22)),
          ),
          child: child,
        ),
      ),
    );
  }
}
