import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/constants.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../data/models/membership.dart';

/// Carte navy de l'abonnement : formule, jours restants en grand et
/// barre du temps écoulé.
class MembershipCard extends StatelessWidget {
  const MembershipCard({super.key, required this.membership, this.onRenew});

  final Membership membership;

  /// Bouton « Renouveler » quand l'abonnement expire bientôt ou a expiré.
  final VoidCallback? onRenew;

  static final _date = DateFormat('d MMM', 'fr_FR');

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final status = membership.statusAt(now);
    final left = membership.daysLeft(now);
    final total = membership.totalDays;
    final elapsed = total == 0 ? 1.0 : 1 - left / total;
    final muted = AppColors.cloud.withValues(alpha: 0.72);

    final label = switch (status) {
      MembershipStatus.active => 'Actif',
      MembershipStatus.expiringSoon => 'Bientôt expiré',
      MembershipStatus.expired => 'Expiré',
      MembershipStatus.suspended => 'Suspendu',
    };
    // Lime quand tout va bien, blanc pour attirer l'œil sinon.
    final badgeColor = status == MembershipStatus.active
        ? AppColors.accent
        : AppColors.cloud;

    return Container(
      padding: const EdgeInsets.all(AppDimens.lg + 4),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mon abonnement',
                      style: AppTextStyles.caption.copyWith(
                        fontSize: 13,
                        color: muted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      membership.planName,
                      style: AppTextStyles.cardTitle.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cloud,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                height: 28,
                padding: const EdgeInsets.symmetric(horizontal: 11),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.navy,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      label,
                      style: AppTextStyles.caption.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.navy,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              AnimatedCounter(
                value: left,
                style: AppTextStyles.headline.copyWith(
                  fontSize: 44,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  color: AppColors.cloud,
                ),
              ),
              const SizedBox(width: AppDimens.sm),
              Text(
                left > 1 ? 'jours restants' : 'jour restant',
                style: AppTextStyles.caption.copyWith(
                  fontSize: 15,
                  color: AppColors.cloud.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.lg),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: elapsed.clamp(0, 1),
              minHeight: 6,
              backgroundColor: AppColors.cloud.withValues(alpha: 0.16),
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: AppDimens.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Depuis le ${_date.format(membership.startDate)}',
                style: AppTextStyles.caption.copyWith(
                  fontSize: 12,
                  color: muted,
                ),
              ),
              Text(
                'Jusqu\'au ${_date.format(membership.endDate)}',
                style: AppTextStyles.caption.copyWith(
                  fontSize: 12,
                  color: muted,
                ),
              ),
            ],
          ),
          if (onRenew != null && status != MembershipStatus.active) ...[
            const SizedBox(height: AppDimens.lg),
            EtButton.accent(
              label: status == MembershipStatus.expired
                  ? 'Renouveler mon abonnement'
                  : 'Renouveler maintenant',
              onPressed: onRenew,
            ),
          ],
        ],
      ),
    );
  }
}

/// Affiché tant que le membre n'a rejoint aucune salle.
class NoGymCard extends StatelessWidget {
  const NoGymCard({super.key, required this.onFind});

  final VoidCallback onFind;

  @override
  Widget build(BuildContext context) {
    return EtCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Rejoins ta salle', style: AppTextStyles.cardTitle),
          const SizedBox(height: AppDimens.xs),
          Text(
            'Pour entrer avec ton QR, réserver tes cours et voir ton abonnement.',
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: AppDimens.lg),
          EtButton(
            label: 'Trouver ma salle',
            icon: Icons.search_rounded,
            onPressed: onFind,
          ),
        ],
      ),
    );
  }
}

/// Affiché tant que le membre n'a pas d'abonnement actif.
class NoMembershipCard extends StatelessWidget {
  const NoMembershipCard({super.key, this.onChoose});

  final VoidCallback? onChoose;

  @override
  Widget build(BuildContext context) {
    return EtCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Pas encore d\'abonnement', style: AppTextStyles.cardTitle),
          const SizedBox(height: AppDimens.xs),
          Text(
            'Choisis une formule pour accéder à la salle et réserver tes cours.',
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: AppDimens.lg),
          EtButton(label: 'Choisir une offre', onPressed: onChoose),
        ],
      ),
    );
  }
}
