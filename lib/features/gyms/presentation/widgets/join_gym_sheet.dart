import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/constants/constants.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../data/models/gym.dart';
import 'gym_logo.dart';

/// Confirmation avant de rejoindre une enseigne. Renvoie `true` si le
/// membre confirme.
Future<bool> showJoinGymSheet(BuildContext context, Gym gym) async {
  final confirmed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _JoinGymSheet(gym: gym),
  );
  return confirmed ?? false;
}

class _JoinGymSheet extends StatelessWidget {
  const _JoinGymSheet({required this.gym});

  final Gym gym;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppDimens.xl,
          AppDimens.md,
          AppDimens.xl,
          AppDimens.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderRaised,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: AppDimens.xl),
            ClipRRect(
                  borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                  child: Image.asset(
                    gym.image,
                    width: double.infinity,
                    height: 170,
                    fit: BoxFit.cover,
                    // Le monogramme reprend la main tant que la photo manque.
                    errorBuilder: (_, _, _) => Container(
                      width: double.infinity,
                      height: 170,
                      alignment: Alignment.center,
                      color: gym.brandColor.withValues(alpha: 0.12),
                      child: GymLogo(gym: gym, size: 76),
                    ),
                  ),
                )
                .animate()
                .scaleXY(
                  begin: 0.94,
                  duration: 500.ms,
                  curve: Curves.easeOutBack,
                )
                .fadeIn(),
            const SizedBox(height: AppDimens.lg),
            Text(
              gym.name,
              style: AppTextStyles.headline.copyWith(fontSize: 26),
            ),
            const SizedBox(height: AppDimens.xs),
            Text(
              gym.tagline,
              style: AppTextStyles.caption.copyWith(fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimens.lg),
            Wrap(
              spacing: AppDimens.sm,
              runSpacing: AppDimens.sm,
              alignment: WrapAlignment.center,
              children: [
                _InfoChip(
                  icon: Icons.storefront_outlined,
                  label: gym.clubsLabel,
                ),
                for (final city in gym.cities)
                  _InfoChip(icon: Icons.place_outlined, label: city),
              ],
            ),
            const SizedBox(height: AppDimens.xl),
            EtCard(
              color: AppColors.surfaceSunken,
              padding: const EdgeInsets.all(AppDimens.md + 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: AppColors.info,
                  ),
                  const SizedBox(width: AppDimens.sm + 2),
                  Expanded(
                    child: Text(
                      'Tu choisiras ensuite ta formule et ta salle principale. '
                      'Ton compte reste le même pour toutes tes enseignes.',
                      style: AppTextStyles.caption,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimens.xl),
            EtButton(
              label: 'Rejoindre ${gym.name}',
              onPressed: () {
                HapticFeedback.mediumImpact();
                Navigator.of(context).pop(true);
              },
            ),
            const SizedBox(height: AppDimens.xs),
            EtButton.ghost(
              label: 'Pas maintenant',
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.md,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusPill),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: AppDimens.xs + 2),
          Text(label, style: AppTextStyles.caption.copyWith(fontSize: 12)),
        ],
      ),
    );
  }
}
