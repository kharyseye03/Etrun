import 'package:flutter/material.dart';

import '../../../../core/constants/constants.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../data/models/gym.dart';
import 'gym_logo.dart';

/// Ligne d'enseigne dans l'annuaire : logo, nom, villes, et action.
class GymTile extends StatelessWidget {
  const GymTile({
    super.key,
    required this.gym,
    required this.joined,
    required this.onTap,
  });

  final Gym gym;
  final bool joined;

  /// `null` quand le membre a déjà rejoint l'enseigne.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return EtCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppDimens.md + 2),
      child: Row(
        children: [
          GymLogo(gym: gym),
          const SizedBox(width: AppDimens.md + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(gym.name, style: AppTextStyles.cardTitle),
                const SizedBox(height: 2),
                Text(
                  gym.tagline,
                  style: AppTextStyles.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppDimens.xs + 2),
                Row(
                  children: [
                    const Icon(
                      Icons.place_outlined,
                      size: 14,
                      color: AppColors.textHint,
                    ),
                    const SizedBox(width: 3),
                    Flexible(
                      child: Text(
                        '${gym.cities.join(' · ')}  —  ${gym.clubsLabel}',
                        style: AppTextStyles.caption.copyWith(
                          fontSize: 12,
                          color: AppColors.textHint,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppDimens.sm),
          joined
              ? const StatusBadge(label: 'Membre', status: BadgeStatus.success)
              : Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceRaised,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    size: 20,
                    color: AppColors.primaryText,
                  ),
                ),
        ],
      ),
    );
  }
}
