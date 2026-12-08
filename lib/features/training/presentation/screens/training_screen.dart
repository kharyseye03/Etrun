import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/widgets.dart';
import '../providers/training_providers.dart';

const _dayNames = [
  'Lundi',
  'Mardi',
  'Mercredi',
  'Jeudi',
  'Vendredi',
  'Samedi',
  'Dimanche',
];

/// Entraînement : à la première visite, une intro qui mène au questionnaire ;
/// ensuite l'objectif, les mensurations et les séances de la semaine.
class TrainingScreen extends ConsumerWidget {
  const TrainingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(memberProfileProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: profile == null
            ? const _Intro()
            : _Dashboard(
                profile: profile,
                history: ref.watch(workoutHistoryProvider),
              ),
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    const steps = [
      (icon: Icons.straighten_rounded, text: 'Tes mensurations'),
      (icon: Icons.flag_rounded, text: 'Ton objectif'),
      (icon: Icons.calendar_today_rounded, text: 'Tes jours d\'entraînement'),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.screenPadding,
        AppDimens.lg,
        AppDimens.screenPadding,
        120,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Entraînement',
            style: AppTextStyles.headline.copyWith(fontSize: 28),
          ),
          const Spacer(),
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: AppColors.navy,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.fitness_center_rounded,
              color: AppColors.accent,
              size: 32,
            ),
          ),
          const SizedBox(height: AppDimens.xl),
          Text(
            'Construisons ton programme',
            style: AppTextStyles.headline.copyWith(fontSize: 26),
          ),
          const SizedBox(height: AppDimens.sm),
          Text(
            'Une minute pour mieux te connaître. On s\'en sert pour te proposer '
            'des séances à ta mesure et suivre tes progrès.',
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppDimens.xl),
          for (final s in steps)
            Padding(
              padding: const EdgeInsets.only(bottom: AppDimens.md),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.navyTint,
                      borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                    ),
                    child: Icon(s.icon, size: 18, color: AppColors.navy),
                  ),
                  const SizedBox(width: AppDimens.md),
                  Text(s.text, style: AppTextStyles.cardTitle),
                ],
              ),
            ),
          const Spacer(),
          EtButton(
            label: 'Commencer',
            trailingArrow: true,
            onPressed: () => context.push(RoutePaths.profileSetup),
          ),
        ].animate(interval: 50.ms).fadeIn(duration: 350.ms).slideY(begin: 0.06),
      ),
    );
  }
}

class _Dashboard extends StatelessWidget {
  const _Dashboard({required this.profile, required this.history});

  final MemberProfile profile;
  final List<WorkoutLog> history;

  static final _date = DateFormat('EEE d MMM', 'fr_FR');

  @override
  Widget build(BuildContext context) {
    final goal = trainingGoals[profile.goal];
    final plan = weekPlan(profile);
    final now = DateTime.now();
    final today = now.weekday - 1;
    final monday = DateUtils.dateOnly(now).subtract(Duration(days: today));
    // Jours de cette semaine (0 = lundi) où une séance a été faite.
    final doneDays = {
      for (final log in history)
        if (!log.date.isBefore(monday)) log.date.weekday - 1,
    };
    final done = doneDays.length.clamp(0, plan.length);
    final next = plan.firstWhere(
      (s) => s.day > today || (s.day == today && !doneDays.contains(today)),
      orElse: () => plan.first,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.screenPadding,
        AppDimens.lg,
        AppDimens.screenPadding,
        120,
      ),
      children: [
        Text(
          'Entraînement',
          style: AppTextStyles.headline.copyWith(fontSize: 28),
        ),
        const SizedBox(height: 2),
        Text(goal.title, style: AppTextStyles.caption.copyWith(fontSize: 14)),
        const SizedBox(height: AppDimens.lg),
        _GoalCard(
          title: goal.title,
          done: done,
          total: plan.length,
          days: profile.days,
        ),
        const SizedBox(height: AppDimens.xl),
        _Section(
          title: next.day == today
              ? 'Ta séance du jour'
              : 'Ta prochaine séance',
        ),
        _NextWorkout(
          dayLabel: next.day == today ? 'Aujourd\'hui' : _dayNames[next.day],
          workout: next.workout,
        ),
        const SizedBox(height: AppDimens.xl),
        _Section(
          title: 'Mes mensurations',
          action: 'Mettre à jour',
          onAction: () => context.push(RoutePaths.profileSetup),
        ),
        _Measurements(profile: profile),
        const SizedBox(height: AppDimens.xl),
        const _Section(title: 'Ma semaine'),
        for (final s in plan)
          _WeekRow(
            day: _dayNames[s.day],
            workout: s.workout,
            done: doneDays.contains(s.day),
            isToday: s.day == today,
          ),
        const SizedBox(height: AppDimens.xl),
        const _Section(title: 'Historique'),
        if (history.isEmpty)
          Text(
            'Tes séances terminées apparaîtront ici.',
            style: AppTextStyles.caption,
          )
        else
          for (final log in history.take(5))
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
                        color: AppColors.accentTint,
                        borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 20,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(width: AppDimens.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(log.name, style: AppTextStyles.cardTitle),
                          const SizedBox(height: 2),
                          Text(
                            '${_date.format(log.date)} · '
                            '${log.duration.inMinutes} min · ${log.sets} séries',
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ].animate(interval: 40.ms).fadeIn(duration: 300.ms).slideY(begin: 0.04),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.md),
      child: Row(
        children: [
          Expanded(child: Text(title, style: AppTextStyles.title)),
          if (action != null)
            Pressable(
              onTap: onAction,
              child: Text(
                action!,
                style: AppTextStyles.button.copyWith(
                  fontSize: 14,
                  decoration: TextDecoration.underline,
                  decorationColor: AppColors.accent,
                  decorationThickness: 3,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Carte navy : objectif, séances faites cette semaine, jours choisis.
class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.title,
    required this.done,
    required this.total,
    required this.days,
  });

  final String title;
  final int done;
  final int total;
  final List<int> days;

  @override
  Widget build(BuildContext context) {
    const letters = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
    final onNavy = AppColors.cloud.withValues(alpha: 0.7);
    return EtCard(
      color: AppColors.navy,
      radius: AppDimens.radiusLg,
      padding: const EdgeInsets.all(AppDimens.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MON OBJECTIF',
                      style: AppTextStyles.badge.copyWith(color: onNavy),
                    ),
                    const SizedBox(height: AppDimens.sm),
                    Text(
                      title,
                      style: AppTextStyles.headline.copyWith(
                        color: AppColors.cloud,
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(height: AppDimens.sm),
                    Text(
                      '$total séance${total > 1 ? 's' : ''} par semaine',
                      style: AppTextStyles.caption.copyWith(color: onNavy),
                    ),
                  ],
                ),
              ),
              ProgressRing(
                value: total == 0 ? 0 : done / total,
                size: 76,
                stroke: 7,
                color: AppColors.accent,
                child: Text(
                  '$done/$total',
                  style: AppTextStyles.data.copyWith(
                    color: AppColors.cloud,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < 7; i++)
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: days.contains(i)
                        ? AppColors.cloud.withValues(alpha: 0.14)
                        : null,
                    border: i == DateTime.now().weekday - 1
                        ? Border.all(color: AppColors.accent, width: 1.5)
                        : null,
                  ),
                  child: Text(
                    letters[i],
                    style: AppTextStyles.cardTitle.copyWith(
                      fontSize: 13,
                      color: days.contains(i)
                          ? AppColors.cloud
                          : AppColors.cloud.withValues(alpha: 0.35),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NextWorkout extends StatelessWidget {
  const _NextWorkout({required this.dayLabel, required this.workout});

  final String dayLabel;
  final Workout workout;

  @override
  Widget build(BuildContext context) {
    return EtCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dayLabel.toUpperCase(),
            style: AppTextStyles.badge.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppDimens.sm),
          Text(workout.name, style: AppTextStyles.title),
          const SizedBox(height: 2),
          Text(workout.focus, style: AppTextStyles.caption),
          const SizedBox(height: AppDimens.md),
          Row(
            children: [
              _Chip(
                icon: Icons.schedule_rounded,
                text: '${workout.minutes} min',
              ),
              const SizedBox(width: AppDimens.sm),
              _Chip(
                icon: Icons.format_list_bulleted_rounded,
                text: '${workout.exercises} exercices',
              ),
            ],
          ),
          const SizedBox(height: AppDimens.lg),
          EtButton(
            label: 'Commencer la séance',
            variant: EtButtonVariant.accent,
            onPressed: () =>
                context.push(RoutePaths.workoutSession, extra: workout),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.navyTint,
        borderRadius: BorderRadius.circular(AppDimens.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.navy),
          const SizedBox(width: 4),
          Text(
            text,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _Measurements extends StatelessWidget {
  const _Measurements({required this.profile});

  final MemberProfile profile;

  @override
  Widget build(BuildContext context) {
    final bmi = profile.bmi;
    final bmiLabel = bmi < 18.5
        ? 'Maigreur'
        : bmi < 25
        ? 'Normal'
        : bmi < 30
        ? 'Surpoids'
        : 'Obésité';
    String kg(double v) => v.toStringAsFixed(1).replaceAll('.', ',');
    final gap = profile.targetWeight - profile.weight;
    final gapLabel = gap.abs() < 0.05
        ? 'Objectif atteint'
        : gap < 0
        ? 'Encore ${kg(-gap)} kg à perdre'
        : 'Encore ${kg(gap)} kg à prendre';
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _Stat(
                label: 'Poids',
                value: profile.weight.toStringAsFixed(1).replaceAll('.', ','),
                unit: 'kg',
              ),
            ),
            const SizedBox(width: AppDimens.sm),
            Expanded(
              child: _Stat(
                label: 'Taille',
                value: '${profile.height}',
                unit: 'cm',
              ),
            ),
            const SizedBox(width: AppDimens.sm),
            Expanded(
              child: _Stat(
                label: 'IMC · $bmiLabel',
                value: bmi.toStringAsFixed(1).replaceAll('.', ','),
                unit: '',
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimens.sm),
        EtCard(
          color: AppColors.accentTint,
          padding: const EdgeInsets.all(AppDimens.md),
          child: Row(
            children: [
              const Icon(Icons.flag_rounded, size: 20, color: AppColors.navy),
              const SizedBox(width: AppDimens.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Poids visé', style: AppTextStyles.caption),
                    Text(gapLabel, style: AppTextStyles.cardTitle),
                  ],
                ),
              ),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: kg(profile.targetWeight),
                      style: AppTextStyles.data.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextSpan(text: ' kg', style: AppTextStyles.caption),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.unit});

  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return EtCard(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: AppDimens.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(fontSize: 11),
          ),
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: AppTextStyles.data.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (unit.isNotEmpty)
                  TextSpan(
                    text: ' $unit',
                    style: AppTextStyles.caption.copyWith(fontSize: 11),
                  ),
              ],
            ),
            maxLines: 1,
          ),
        ],
      ),
    );
  }
}

class _WeekRow extends StatelessWidget {
  const _WeekRow({
    required this.day,
    required this.workout,
    required this.done,
    required this.isToday,
  });

  final String day;
  final Workout workout;
  final bool done;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.sm),
      child: EtCard(
        padding: const EdgeInsets.all(AppDimens.md),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: done ? AppColors.accentTint : AppColors.navyTint,
                borderRadius: BorderRadius.circular(AppDimens.radiusSm),
              ),
              child: Icon(
                done ? Icons.check_rounded : Icons.fitness_center_rounded,
                size: 20,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(width: AppDimens.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(workout.name, style: AppTextStyles.cardTitle),
                  const SizedBox(height: 2),
                  Text(
                    '$day · ${workout.minutes} min',
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
            if (isToday)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                ),
                child: Text(
                  'Aujourd\'hui',
                  style: AppTextStyles.badge.copyWith(
                    color: AppColors.onAccent,
                  ),
                ),
              )
            else if (done)
              Text(
                'Fait',
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
