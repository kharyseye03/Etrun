import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../gyms/presentation/providers/gyms_providers.dart';
import '../../../home/presentation/providers/home_providers.dart';

/// Confirmation d'achat : l'abonnement est actif, la carte d'accès aussi.
class PlanConfirmedScreen extends ConsumerWidget {
  const PlanConfirmedScreen({super.key});

  static final _date = DateFormat('d MMMM y', 'fr_FR');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gym = ref.watch(selectedGymProvider);
    final membership = ref.watch(membershipProvider);

    return Scaffold(
      backgroundColor: AppColors.navy,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.screenPadding),
          child: Column(
            children: [
              const Spacer(),
              Container(
                    width: 96,
                    height: 96,
                    decoration: const BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 52,
                      color: AppColors.navy,
                    ),
                  )
                  .animate()
                  .scale(
                    begin: const Offset(0.4, 0.4),
                    duration: 500.ms,
                    curve: Curves.easeOutBack,
                  )
                  .fadeIn(duration: 300.ms),
              const SizedBox(height: AppDimens.xl),
              Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(
                      text: 'Bienvenue chez\n',
                      style: TextStyle(fontWeight: FontWeight.w300),
                    ),
                    TextSpan(
                      text: '${gym?.name ?? 'ta salle'}.',
                      style: const TextStyle(color: AppColors.accent),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
                style: AppTextStyles.headline.copyWith(
                  fontSize: 30,
                  color: AppColors.cloud,
                ),
              ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
              const SizedBox(height: AppDimens.md),
              if (membership != null)
                Text(
                  'Ton abonnement ${membership.planName} est actif '
                  'jusqu\'au ${_date.format(membership.endDate)}.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 15,
                    color: AppColors.cloud.withValues(alpha: 0.8),
                  ),
                ).animate().fadeIn(delay: 300.ms, duration: 400.ms),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.qr_code_scanner_rounded,
                    size: 18,
                    color: AppColors.accent,
                  ),
                  const SizedBox(width: AppDimens.sm),
                  Flexible(
                    child: Text(
                      'Ta carte d\'accès t\'attend dans le bouton QR.',
                      style: AppTextStyles.caption.copyWith(
                        fontSize: 13,
                        color: AppColors.cloud.withValues(alpha: 0.8),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimens.md),
              EtButton.accent(
                label: 'C\'est parti',
                onPressed: () => context.go(RoutePaths.home),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
