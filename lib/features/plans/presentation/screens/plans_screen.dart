import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../gyms/presentation/providers/gyms_providers.dart';
import '../../data/models/plan.dart';
import '../providers/plans_providers.dart';
import '../widgets/plan_tile.dart';

/// Les offres : liste des formules. Celle qu'on touche s'étire et montre
/// son prix, ce qu'elle inclut et l'économie faite.
class PlansScreen extends ConsumerStatefulWidget {
  const PlansScreen({super.key});

  @override
  ConsumerState<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends ConsumerState<PlansScreen> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    final gym = ref.watch(selectedGymProvider);
    final plans = ref.watch(plansProvider);
    // Ouvre sur l'offre mise en avant.
    final selected = plans
        .where((p) => p.id == (_selectedId ?? _popularId(plans)))
        .firstOrNull;
    final monthly = plans.where((p) => p.months == 1).firstOrNull;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppDimens.screenPadding,
                  AppDimens.md,
                  AppDimens.screenPadding,
                  AppDimens.xl,
                ),
                children: [
                  Row(
                    children: [
                      const EtBackButton(),
                      const SizedBox(width: AppDimens.md),
                      if (gym != null)
                        Text(
                          gym.name,
                          style: AppTextStyles.caption.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppDimens.xl),
                  Text.rich(
                    const TextSpan(
                      children: [
                        TextSpan(
                          text: 'Choisis ton ',
                          style: TextStyle(fontWeight: FontWeight.w300),
                        ),
                        TextSpan(text: 'offre.'),
                      ],
                    ),
                    style: AppTextStyles.headline.copyWith(fontSize: 30),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Ton QR d\'entrée est prêt dès le paiement.',
                    style: AppTextStyles.caption.copyWith(fontSize: 14),
                  ),
                  const SizedBox(height: AppDimens.xl),
                  for (final plan in plans) ...[
                    PlanTile(
                      plan: plan,
                      selected: plan.id == selected?.id,
                      monthly: monthly,
                      onTap: () => setState(() => _selectedId = plan.id),
                    ),
                    const SizedBox(height: 14),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.screenPadding,
                AppDimens.md,
                AppDimens.screenPadding,
                AppDimens.md,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: EtButton(
                label: selected == null
                    ? 'Continuer'
                    : 'Continuer · ${formatFcfa(selected.price)}',
                trailingArrow: true,
                onPressed: selected == null
                    ? null
                    : () => context.push(RoutePaths.planRecap, extra: selected),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String? _popularId(List<Plan> plans) =>
      plans.where((p) => p.popular).firstOrNull?.id;
}
