import 'package:flutter/material.dart';

import '../../../../core/constants/constants.dart';
import '../../../../shared/widgets/widgets.dart';

/// Avatar (initiales tant qu'il n'y a pas de photo), « Bonjour Awa », la
/// salle ouverte touchable pour en changer, puis la cloche.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.firstName,
    required this.lastName,
    required this.gymName,
    required this.onGymTap,
    required this.onAvatarTap,
    required this.onBellTap,
    this.unread = 0,
  });

  /// Ouvre les notifications ; un point navy tant qu'il y a du non lu.
  final VoidCallback onBellTap;
  final int unread;

  final String firstName;
  final String lastName;

  /// Salle ouverte, ou `null` si le membre n'en a pas encore.
  final String? gymName;
  final VoidCallback onGymTap;

  /// Ouvre le profil.
  final VoidCallback onAvatarTap;

  String get _initials => [
    firstName,
    lastName,
  ].where((s) => s.isNotEmpty).map((s) => s[0].toUpperCase()).join();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Pressable(
          onTap: onAvatarTap,
          child: Semantics(
            button: true,
            label: 'Mon profil',
            // Anneau clair séparé du rond par un liseré blanc.
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: AppColors.navyTint,
                shape: BoxShape.circle,
              ),
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                ),
                child: Container(
                  width: 50,
                  height: 50,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.navy,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    _initials,
                    style: AppTextStyles.cardTitle.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.cloud,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppDimens.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(
                      text: 'Bonjour ',
                      style: TextStyle(fontWeight: FontWeight.w300),
                    ),
                    TextSpan(text: firstName),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.headline.copyWith(fontSize: 24),
              ),
              const SizedBox(height: 2),
              // Le chevron dit qu'on peut toucher pour changer de salle.
              Pressable(
                onTap: onGymTap,
                child: Semantics(
                  button: true,
                  label: 'Changer de salle',
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.place_outlined,
                        size: 15,
                        color: AppColors.textPrimary,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          gymName ?? 'Choisir ma salle',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 18,
                        color: AppColors.textPrimary,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppDimens.md),
        Pressable(
          onTap: onBellTap,
          child: Semantics(
            button: true,
            label: unread > 0
                ? 'Notifications, $unread non lues'
                : 'Notifications',
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(Icons.notifications_none_rounded, size: 23),
                  if (unread > 0)
                    Positioned(
                      top: 11,
                      right: 12,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: AppColors.navy,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.surface,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
