import 'package:flutter/material.dart';

import '../../../../core/constants/constants.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../gyms/data/models/gym.dart';
import '../../../starter/presentation/widgets/glass.dart';

/// Grande carte photo pour un membre qui a rejoint sa salle mais n'a pas
/// encore d'abonnement : bienvenue et accès aux offres.
class WelcomeGymCard extends StatelessWidget {
  const WelcomeGymCard({super.key, required this.gym, required this.onPlans});

  final Gym gym;
  final VoidCallback onPlans;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: 196,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              gym.image,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  const ColoredBox(color: AppColors.navy),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  // Assez sombre pour que le texte blanc tienne même sur
                  // une photo très claire.
                  stops: const [0, 0.35, 1],
                  colors: [
                    Colors.black.withValues(alpha: 0.25),
                    AppColors.navy.withValues(alpha: 0.45),
                    AppColors.navy.withValues(alpha: 0.96),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 14,
              left: 14,
              child: Glass(
                child: SizedBox(
                  height: 28,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 11),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: AppColors.accent,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Nouveau membre',
                          style: AppTextStyles.caption.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.cloud,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 18,
              right: 18,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(
                          text: 'Bienvenue chez ',
                          style: TextStyle(fontWeight: FontWeight.w300),
                        ),
                        TextSpan(
                          text: '${gym.name}.',
                          style: const TextStyle(color: AppColors.accent),
                        ),
                      ],
                    ),
                    style: AppTextStyles.headline.copyWith(
                      fontSize: 24,
                      height: 1.1,
                      color: AppColors.cloud,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Choisis ton offre pour entrer avec ton QR.',
                    style: AppTextStyles.caption.copyWith(
                      fontSize: 13,
                      color: AppColors.cloud.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Pressable(
                      onTap: onPlans,
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.only(left: 16, right: 5),
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(
                            AppDimens.radiusPill,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Choisir une offre',
                              style: AppTextStyles.button.copyWith(
                                fontSize: 14,
                                color: AppColors.navy,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              width: 30,
                              height: 30,
                              decoration: const BoxDecoration(
                                color: AppColors.navy,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.arrow_forward_rounded,
                                size: 16,
                                color: AppColors.accent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
