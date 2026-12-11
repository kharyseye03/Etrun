import 'package:flutter/material.dart';

import '../../../../core/constants/constants.dart';
import '../../../../shared/widgets/widgets.dart';

/// La semaine en 7 ronds : navy coché pour une séance faite, contour pour
/// aujourd'hui, gris clair sinon.
class WeekCard extends StatelessWidget {
  const WeekCard({super.key, required this.done, required this.goal});

  /// Du lundi au dimanche.
  final List<bool> done;
  final int goal;

  static const _days = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now().weekday - 1;
    final count = done.where((d) => d).length;

    return EtCard(
      radius: 22,
      padding: const EdgeInsets.all(AppDimens.lg),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Ma semaine',
                  style: AppTextStyles.cardTitle.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '$count séance${count > 1 ? 's' : ''} sur $goal',
                style: AppTextStyles.caption.copyWith(fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < 7; i++)
                Column(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: done[i]
                            ? AppColors.navy
                            : i == today
                            ? AppColors.surface
                            : AppColors.navyTint,
                        border: i == today && !done[i]
                            ? Border.all(color: AppColors.accent, width: 2)
                            : null,
                      ),
                      child: done[i]
                          ? const Icon(
                              Icons.check_rounded,
                              size: 18,
                              color: AppColors.accent,
                            )
                          : null,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _days[i],
                      style: AppTextStyles.caption.copyWith(
                        fontSize: 12,
                        fontWeight: i == today ? FontWeight.w700 : null,
                        color: i == today
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
