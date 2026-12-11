import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/constants.dart';
import '../../../../shared/widgets/widgets.dart';

/// Activité du jour : anneau de l'objectif global et trois mesures.
class TodayActivityCard extends StatelessWidget {
  const TodayActivityCard({
    super.key,
    required this.steps,
    required this.stepsGoal,
    required this.kcal,
    required this.kcalGoal,
    required this.minutes,
    required this.minutesGoal,
  });

  final int steps;
  final int stepsGoal;
  final int kcal;
  final int kcalGoal;
  final int minutes;
  final int minutesGoal;

  static final _number = NumberFormat.decimalPattern('fr_FR');

  double _ratio(int value, int goal) =>
      goal == 0 ? 0 : (value / goal).clamp(0, 1).toDouble();

  @override
  Widget build(BuildContext context) {
    // L'objectif global est la moyenne des trois.
    final overall =
        (_ratio(steps, stepsGoal) +
            _ratio(kcal, kcalGoal) +
            _ratio(minutes, minutesGoal)) /
        3;

    return EtCard(
      radius: 22,
      padding: const EdgeInsets.all(AppDimens.lg),
      child: Row(
        children: [
          ProgressRing(
            value: overall,
            size: 104,
            stroke: 10,
            color: AppColors.navy,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${(overall * 100).round()}%',
                  style: AppTextStyles.headline.copyWith(fontSize: 24),
                ),
                Text(
                  'de l\'objectif',
                  style: AppTextStyles.caption.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              children: [
                _Metric(
                  icon: Icons.directions_walk_rounded,
                  label: 'Pas',
                  value: _number.format(steps),
                  goal: _number.format(stepsGoal),
                ),
                const SizedBox(height: AppDimens.md),
                _Metric(
                  icon: Icons.local_fire_department_outlined,
                  label: 'Calories',
                  value: '$kcal',
                  goal: '$kcalGoal kcal',
                ),
                const SizedBox(height: AppDimens.md),
                _Metric(
                  icon: Icons.timer_outlined,
                  label: 'Temps actif',
                  value: '$minutes',
                  goal: '$minutesGoal min',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.icon,
    required this.label,
    required this.value,
    required this.goal,
  });

  final IconData icon;
  final String label;
  final String value;
  final String goal;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.navy,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 18, color: AppColors.accent),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.caption.copyWith(fontSize: 12)),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: value),
                    TextSpan(
                      text: ' / $goal',
                      style: const TextStyle(
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                style: AppTextStyles.cardTitle.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
