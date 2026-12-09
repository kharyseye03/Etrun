import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/constants.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../plans/presentation/providers/plans_providers.dart';
import '../../../plans/presentation/widgets/plan_tile.dart' show formatFcfa;

/// Historique d'achats : formule, salle, date, moyen de paiement, montant.
class PurchasesScreen extends ConsumerWidget {
  const PurchasesScreen({super.key});

  static final _date = DateFormat('d MMMM y', 'fr_FR');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final purchases = ref.watch(purchasesProvider);
    final total = purchases.fold(0, (n, p) => n + p.amount);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppDimens.screenPadding,
            AppDimens.md,
            AppDimens.screenPadding,
            AppDimens.xl,
          ),
          children: [
            const Align(alignment: Alignment.centerLeft, child: EtBackButton()),
            const SizedBox(height: AppDimens.lg),
            Text(
              'Historique d\'achats',
              style: AppTextStyles.headline.copyWith(fontSize: 28),
            ),
            const SizedBox(height: 2),
            Text(
              purchases.isEmpty
                  ? 'Aucun achat pour le moment'
                  : '${purchases.length} achat${purchases.length > 1 ? 's' : ''}'
                        ' · ${formatFcfa(total)} au total',
              style: AppTextStyles.caption.copyWith(fontSize: 14),
            ),
            const SizedBox(height: AppDimens.lg),
            if (purchases.isEmpty)
              const EmptyState(
                icon: Icons.receipt_long_outlined,
                title: 'Pas encore d\'achat',
                message:
                    'Tes abonnements achetés dans l\'app apparaîtront ici.',
              ),
            for (final (i, p) in purchases.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: AppDimens.sm),
                child: EtCard(
                  padding: const EdgeInsets.all(AppDimens.md),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.navyTint,
                          borderRadius: BorderRadius.circular(
                            AppDimens.radiusSm,
                          ),
                        ),
                        child: const Icon(
                          Icons.receipt_long_outlined,
                          size: 20,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: AppDimens.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.plan, style: AppTextStyles.cardTitle),
                            const SizedBox(height: 2),
                            Text(
                              '${p.gym} · ${_date.format(p.date)}',
                              style: AppTextStyles.caption.copyWith(
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              p.method.label,
                              style: AppTextStyles.caption.copyWith(
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        formatFcfa(p.amount),
                        style: AppTextStyles.data.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ).animate(delay: (40 * i).ms).fadeIn(duration: 300.ms),
          ],
        ),
      ),
    );
  }
}
