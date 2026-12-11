import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/constants.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../data/models/plan.dart';

final _fcfa = NumberFormat.decimalPattern('fr_FR');

/// « 65 000 F ».
String formatFcfa(int amount) => '${_fcfa.format(amount)} F';

/// Une formule. Repliée : ligne blanche avec le prix. Choisie : carte navy
/// étirée avec le prix en grand, ce qui est inclus et l'économie.
class PlanTile extends StatelessWidget {
  const PlanTile({
    super.key,
    required this.plan,
    required this.selected,
    required this.monthly,
    required this.onTap,
  });

  final Plan plan;
  final bool selected;

  /// Formule mensuelle, pour calculer l'économie des formules longues.
  final Plan? monthly;
  final VoidCallback onTap;

  static const _duration = Duration(milliseconds: 280);

  /// Prix par mois arrondi à la centaine (« 21 700 F », pas « 21 666 F »).
  int? get _perMonth =>
      plan.months > 1 ? (plan.price / plan.months / 100).round() * 100 : null;

  int? get _saving {
    final m = monthly;
    if (m == null || plan.months <= 1) return null;
    final saving = m.price * plan.months - plan.price;
    return saving > 0 ? saving : null;
  }

  @override
  Widget build(BuildContext context) {
    final fg = selected ? AppColors.cloud : AppColors.textPrimary;
    final sub = selected
        ? AppColors.cloud.withValues(alpha: 0.75)
        : AppColors.textSecondary;
    final saving = _saving;

    return Semantics(
      selected: selected,
      button: true,
      label: '${plan.name}, ${formatFcfa(plan.price)}',
      child: Pressable(
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedContainer(
              duration: _duration,
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.all(AppDimens.md),
              decoration: BoxDecoration(
                color: selected ? AppColors.navy : AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selected ? AppColors.accent : AppColors.border,
                  width: 1.5,
                ),
              ),
              child: AnimatedSize(
                duration: _duration,
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _Radio(selected: selected),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                plan.name,
                                style: AppTextStyles.cardTitle.copyWith(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: fg,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${plan.durationLabel} · ${plan.gymsLabel}',
                                style: AppTextStyles.caption.copyWith(
                                  fontSize: 12,
                                  color: sub,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Repliée, le prix est à droite ; étirée, il passe
                        // en grand en dessous.
                        if (!selected)
                          Text(
                            formatFcfa(plan.price),
                            style: AppTextStyles.cardTitle.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      ],
                    ),
                    if (selected) ...[
                      const SizedBox(height: AppDimens.md),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            formatFcfa(plan.price),
                            style: AppTextStyles.headline.copyWith(
                              fontSize: 32,
                              fontWeight: FontWeight.w700,
                              color: AppColors.cloud,
                            ),
                          ),
                          if (_perMonth != null) ...[
                            const SizedBox(width: AppDimens.sm),
                            Text(
                              'soit ${formatFcfa(_perMonth!)} / mois',
                              style: AppTextStyles.caption.copyWith(
                                fontSize: 13,
                                color: sub,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: AppDimens.md),
                      Divider(
                        height: 1,
                        color: AppColors.cloud.withValues(alpha: 0.16),
                      ),
                      const SizedBox(height: AppDimens.md),
                      for (final perk in plan.perks) ...[
                        Row(
                          children: [
                            const Icon(
                              Icons.check_rounded,
                              size: 18,
                              color: AppColors.accent,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                perk,
                                style: AppTextStyles.caption.copyWith(
                                  fontSize: 14,
                                  color: AppColors.cloud,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                      ],
                      if (saving != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          'Tu économises ${formatFcfa(saving)} par rapport au mensuel',
                          style: AppTextStyles.caption.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.accent,
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
            if (plan.popular)
              Positioned(
                top: -11,
                left: 16,
                child: Container(
                  height: 22,
                  padding: const EdgeInsets.symmetric(horizontal: 9),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                  ),
                  child: Text(
                    'Le plus choisi',
                    style: AppTextStyles.caption.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onAccent,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: PlanTile._duration,
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? AppColors.accent : Colors.transparent,
        border: Border.all(
          color: selected ? AppColors.accent : AppColors.borderRaised,
          width: 2,
        ),
      ),
      child: selected
          ? const Icon(Icons.check_rounded, size: 14, color: AppColors.navy)
          : null,
    );
  }
}
