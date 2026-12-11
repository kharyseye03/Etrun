import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/constants.dart';
import 'pressable.dart';

/// Bouton retour rond, commun à tous les écrans hors barre du bas.
class EtBackButton extends StatelessWidget {
  const EtBackButton({super.key, this.onTap, this.filled = false});

  /// Par défaut : revient à l'écran précédent.
  final VoidCallback? onTap;

  /// Rond navy à flèche lime, au lieu du rond blanc.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Pressable(
      onTap: onTap ?? () => context.pop(),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: dark
              ? AppColors.inkCard
              : filled
              ? AppColors.navy
              : AppColors.surface,
          shape: BoxShape.circle,
          border: filled || dark ? null : Border.all(color: AppColors.border),
        ),
        child: Icon(
          Icons.arrow_back_rounded,
          size: 20,
          color: dark
              ? AppColors.lime
              : filled
              ? AppColors.accent
              : AppColors.textPrimary,
        ),
      ),
    );
  }
}
