import 'package:flutter/material.dart';

import '../../../../core/constants/constants.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../data/models/gym.dart';
import 'gym_logo.dart';

/// Ligne d'enseigne dans l'annuaire : photo, nom, villes, et action.
class GymTile extends StatelessWidget {
  const GymTile({
    super.key,
    required this.gym,
    required this.joined,
    required this.onTap,
  });

  static const _photo = 84.0;

  final Gym gym;
  final bool joined;

  /// `null` quand le membre a déjà rejoint l'enseigne.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final meta = AppTextStyles.caption.copyWith(fontSize: 12);

    return EtCard(
      onTap: onTap,
      radius: AppDimens.radiusLg,
      padding: const EdgeInsets.all(AppDimens.md),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppDimens.radiusMd + 2),
            child: Image.asset(
              gym.image,
              width: _photo,
              height: _photo,
              fit: BoxFit.cover,
              // Tant que la photo manque, le monogramme prend sa place.
              errorBuilder: (_, _, _) => GymLogo(gym: gym, size: _photo),
            ),
          ),
          const SizedBox(width: AppDimens.md + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  gym.name,
                  style: AppTextStyles.cardTitle.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  gym.tagline,
                  style: AppTextStyles.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppDimens.sm),
                Row(
                  children: [
                    const Icon(
                      Icons.place_rounded,
                      size: 15,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 3),
                    Flexible(
                      child: Text(
                        gym.cities.join(' - '),
                        style: meta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 12,
                      margin: const EdgeInsets.symmetric(
                        horizontal: AppDimens.sm,
                      ),
                      color: AppColors.border,
                    ),
                    const Icon(
                      Icons.groups_rounded,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(gym.clubsLabel, style: meta),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppDimens.sm),
          joined
              ? const StatusBadge(label: 'Membre', status: BadgeStatus.success)
              : Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    color: AppColors.navy,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    size: 22,
                    color: AppColors.accent,
                  ),
                ),
        ],
      ),
    );
  }
}
