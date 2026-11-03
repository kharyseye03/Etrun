import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/constants.dart';
import 'pressable.dart';

/// Bouton retour rond, commun à tous les écrans hors barre du bas.
class EtBackButton extends StatelessWidget {
  const EtBackButton({super.key, this.onTap});

  /// Par défaut : revient à l'écran précédent.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap ?? () => context.pop(),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
        ),
        child: const Icon(Icons.arrow_back_rounded, size: 20),
      ),
    );
  }
}
