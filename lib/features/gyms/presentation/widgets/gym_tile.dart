import 'package:flutter/material.dart';

import '../../../../core/constants/constants.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../starter/presentation/widgets/glass.dart';
import '../../data/models/gym.dart';
import 'gym_logo.dart';

/// Carte d'enseigne dans l'annuaire : grande photo, voile navy en bas, nom,
/// villes et salles, puis « Rejoindre » (verre) ou « Membre » (lime).
class GymTile extends StatelessWidget {
  const GymTile({
    super.key,
    required this.gym,
    required this.joined,
    required this.onTap,
  });

  static const _height = 158.0;
  static const _radius = 22.0;

  final Gym gym;
  final bool joined;

  /// `null` quand le membre a déjà rejoint l'enseigne.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_radius),
        child: SizedBox(
          height: _height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                gym.image,
                fit: BoxFit.cover,
                alignment: const Alignment(0, 0.2),
                // Tant que la photo manque, le monogramme prend sa place.
                errorBuilder: (_, _, _) => ColoredBox(
                  color: AppColors.navy,
                  child: Center(child: GymLogo(gym: gym, size: 64)),
                ),
              ),
              // Léger voile noir sur toute la photo, puis voile navy en bas,
              // pour que le texte blanc ressorte quelle que soit l'image.
              ColoredBox(color: Colors.black.withValues(alpha: 0.22)),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.35, 1],
                    colors: [
                      AppColors.navy.withValues(alpha: 0),
                      AppColors.navy.withValues(alpha: 0.92),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 18,
                right: 18,
                bottom: 16,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            gym.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.cardTitle.copyWith(
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                              color: AppColors.cloud,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${gym.cities.join(', ')} · ${gym.clubsLabel}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              fontSize: 13,
                              color: AppColors.cloud.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppDimens.md),
                    joined ? const _MemberPill() : const _JoinPill(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MemberPill extends StatelessWidget {
  const _MemberPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(AppDimens.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_rounded, size: 15, color: AppColors.onAccent),
          const SizedBox(width: 6),
          Text(
            'Membre',
            style: AppTextStyles.button.copyWith(
              fontSize: 13,
              color: AppColors.onAccent,
            ),
          ),
        ],
      ),
    );
  }
}

class _JoinPill extends StatelessWidget {
  const _JoinPill();

  @override
  Widget build(BuildContext context) {
    return Glass(
      child: SizedBox(
        height: 36,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Center(
            widthFactor: 1,
            child: Text(
              'Rejoindre',
              style: AppTextStyles.button.copyWith(
                fontSize: 13,
                color: AppColors.cloud,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
