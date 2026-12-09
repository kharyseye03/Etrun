import 'package:flutter/material.dart';

import '../../core/constants/constants.dart';
import 'pressable.dart';

enum EtButtonVariant { primary, secondary, ghost, accent }

/// Bouton de l'app. Une seule variante [EtButtonVariant.primary] par écran.
class EtButton extends StatelessWidget {
  const EtButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.variant = EtButtonVariant.primary,
    this.expand = true,
    this.trailingArrow = false,
  });

  const EtButton.secondary({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.expand = true,
  }) : variant = EtButtonVariant.secondary,
       trailingArrow = false;

  const EtButton.ghost({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.expand = false,
  }) : variant = EtButtonVariant.ghost,
       trailingArrow = false;

  /// Bouton lime, pour les écrans navy ou photo.
  const EtButton.accent({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.expand = true,
  }) : variant = EtButtonVariant.accent,
       trailingArrow = false;

  final String label;

  /// Libellé à gauche et pastille lime avec une flèche à droite, comme le
  /// bouton glissable de l'onboarding.
  final bool trailingArrow;
  final VoidCallback? onPressed;
  final IconData? icon;
  final EtButtonVariant variant;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    // Sur fond sombre, le bouton principal passe en lime : seul aplat vif.
    final dark = Theme.of(context).brightness == Brightness.dark;
    final (background, foreground, borderColor) = switch (variant) {
      EtButtonVariant.primary when dark => (
        AppColors.lime,
        AppColors.ink,
        Colors.transparent,
      ),
      EtButtonVariant.primary => (
        AppColors.primary,
        AppColors.onPrimary,
        Colors.transparent,
      ),
      EtButtonVariant.secondary => (
        AppColors.surface,
        AppColors.textPrimary,
        AppColors.border,
      ),
      EtButtonVariant.ghost => (
        Colors.transparent,
        dark ? AppColors.inkMuted : AppColors.textSecondary,
        Colors.transparent,
      ),
      EtButtonVariant.accent => (
        AppColors.accent,
        AppColors.onAccent,
        Colors.transparent,
      ),
    };

    return Pressable(
      onTap: onPressed,
      child: AnimatedOpacity(
        opacity: onPressed == null ? 0.4 : 1,
        duration: const Duration(milliseconds: 200),
        child: Container(
          height: AppDimens.buttonHeight,
          width: expand ? double.infinity : null,
          padding: trailingArrow
              ? const EdgeInsets.only(left: AppDimens.xl, right: 6)
              : const EdgeInsets.symmetric(horizontal: AppDimens.xl),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(AppDimens.radiusPill),
            border: Border.all(color: borderColor),
          ),
          child: trailingArrow
              ? Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        style: AppTextStyles.button.copyWith(color: foreground),
                      ),
                    ),
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: dark ? AppColors.ink : AppColors.accent,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        size: 20,
                        color: dark ? AppColors.lime : AppColors.onAccent,
                      ),
                    ),
                  ],
                )
              : Row(
                  mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 20, color: foreground),
                      const SizedBox(width: AppDimens.sm),
                    ],
                    Text(
                      label,
                      style: AppTextStyles.button.copyWith(color: foreground),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
