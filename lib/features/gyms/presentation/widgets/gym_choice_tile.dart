import 'package:flutter/material.dart';

import '../../../../core/constants/constants.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../data/models/gym.dart';
import 'gym_logo.dart';

/// Enseigne rejointe, sélectionnable : bordure et coche vertes si ouverte.
class GymChoiceTile extends StatelessWidget {
  const GymChoiceTile({
    super.key,
    required this.gym,
    required this.selected,
    required this.subscribed,
    required this.onTap,
  });

  final Gym gym;
  final bool selected;

  /// Le membre a un abonnement actif dans cette enseigne.
  final bool subscribed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(AppDimens.md + 2),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.06)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(
            color: selected ? AppColors.primaryText : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            GymLogo(gym: gym),
            const SizedBox(width: AppDimens.md + 2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(gym.name, style: AppTextStyles.cardTitle),
                  const SizedBox(height: AppDimens.xs + 2),
                  subscribed
                      ? const StatusBadge(
                          label: 'Abonné',
                          status: BadgeStatus.success,
                        )
                      : Text(
                          'Pas encore d\'abonnement',
                          style: AppTextStyles.caption.copyWith(fontSize: 12),
                        ),
                ],
              ),
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, anim) =>
                  ScaleTransition(scale: anim, child: child),
              child: selected
                  ? Container(
                      key: const ValueKey(true),
                      width: 26,
                      height: 26,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 18,
                        color: AppColors.onPrimary,
                      ),
                    )
                  : Container(
                      key: const ValueKey(false),
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.borderRaised),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
