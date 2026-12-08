import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../gyms/presentation/providers/gyms_providers.dart';
import '../../data/models/gym_class.dart';
import '../providers/classes_providers.dart';

/// Planning : les cours de la salle jour par jour, sur 7 jours.
class PlanningScreen extends ConsumerStatefulWidget {
  const PlanningScreen({super.key});

  @override
  ConsumerState<PlanningScreen> createState() => _PlanningScreenState();
}

class _PlanningScreenState extends ConsumerState<PlanningScreen> {
  final _today = DateUtils.dateOnly(DateTime.now());
  late DateTime _day = _today;

  @override
  Widget build(BuildContext context) {
    final gym = ref.watch(selectedGymProvider);
    final classes = ref.watch(classesForDayProvider(_day));
    final bookings = ref.watch(bookingsProvider);
    final now = DateTime.now();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.screenPadding,
                AppDimens.lg,
                AppDimens.screenPadding,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Planning',
                    style: AppTextStyles.headline.copyWith(fontSize: 28),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    gym == null
                        ? 'Choisis ta salle pour voir ses cours'
                        : 'Les cours de ${gym.name}',
                    style: AppTextStyles.caption.copyWith(fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimens.lg),
            _DayStrip(
              start: _today,
              selected: _day,
              onSelect: (d) => setState(() => _day = d),
            ),
            const SizedBox(height: AppDimens.md),
            Expanded(
              child: classes.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(AppDimens.xl),
                        child: EmptyState(
                          icon: Icons.event_busy_rounded,
                          title: 'Aucun cours',
                          message: 'Rien de prévu ce jour-là.',
                        ),
                      ),
                    )
                  : ListView.separated(
                      key: ValueKey(_day),
                      // Marge basse : la barre du bas passe par-dessus.
                      padding: const EdgeInsets.fromLTRB(
                        AppDimens.screenPadding,
                        AppDimens.sm,
                        AppDimens.screenPadding,
                        130,
                      ),
                      itemCount: classes.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppDimens.sm + 2),
                      itemBuilder: (_, i) {
                        final c = classes[i];
                        return _ClassRow(
                              course: c,
                              past: c.endsAt.isBefore(now),
                              booked: bookings.booked.contains(c.id),
                              waitlisted: bookings.waitlisted.contains(c.id),
                              onTap: () => context.push(
                                RoutePaths.classDetail,
                                extra: c,
                              ),
                            )
                            .animate(delay: (40 * i).ms)
                            .fadeIn(duration: 300.ms)
                            .slideY(begin: 0.08);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bande des 7 prochains jours, le jour choisi en navy.
class _DayStrip extends StatelessWidget {
  const _DayStrip({
    required this.start,
    required this.selected,
    required this.onSelect,
  });

  final DateTime start;
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

  static final _weekday = DateFormat('EEE', 'fr_FR');

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 72,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.screenPadding,
        ),
        itemCount: 7,
        separatorBuilder: (_, _) => const SizedBox(width: AppDimens.sm),
        itemBuilder: (_, i) {
          final day = start.add(Duration(days: i));
          final on = day == selected;
          final label = i == 0
              ? 'AUJ.'
              : _weekday.format(day).replaceAll('.', '').toUpperCase();
          return Semantics(
            button: true,
            selected: on,
            label: DateFormat('EEEE d MMMM', 'fr_FR').format(day),
            child: Pressable(
              onTap: () => onSelect(day),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: 56,
                decoration: BoxDecoration(
                  color: on ? AppColors.navy : AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: on ? AppColors.navy : AppColors.border,
                    width: 1.5,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      label,
                      style: AppTextStyles.caption.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: on
                            ? AppColors.cloud.withValues(alpha: 0.75)
                            : AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${day.day}',
                      style: AppTextStyles.cardTitle.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: on ? AppColors.cloud : AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ClassRow extends StatelessWidget {
  const _ClassRow({
    required this.course,
    required this.past,
    required this.booked,
    required this.waitlisted,
    required this.onTap,
  });

  final GymClass course;
  final bool past;
  final bool booked;
  final bool waitlisted;
  final VoidCallback onTap;

  static final _hour = DateFormat('HH:mm', 'fr_FR');

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: past ? 0.45 : 1,
      child: EtCard(
        onTap: onTap,
        radius: 18,
        padding: const EdgeInsets.all(AppDimens.md),
        child: Row(
          children: [
            SizedBox(
              width: 52,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _hour.format(course.startsAt),
                    style: AppTextStyles.cardTitle.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${course.durationMinutes} min',
                    style: AppTextStyles.caption.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            Container(
              width: 1,
              height: 36,
              margin: const EdgeInsets.symmetric(horizontal: AppDimens.md),
              color: AppColors.border,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.name,
                    style: AppTextStyles.cardTitle.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${course.studio} · ${course.coach}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppDimens.sm),
            _Status(
              course: course,
              past: past,
              booked: booked,
              waitlisted: waitlisted,
            ),
          ],
        ),
      ),
    );
  }
}

/// Pastille à droite : réservé, en attente, complet, places ou terminé.
class _Status extends StatelessWidget {
  const _Status({
    required this.course,
    required this.past,
    required this.booked,
    required this.waitlisted,
  });

  final GymClass course;
  final bool past;
  final bool booked;
  final bool waitlisted;

  @override
  Widget build(BuildContext context) {
    final (text, bg, fg) = switch (true) {
      _ when booked => ('Réservé', AppColors.accent, AppColors.navy),
      _ when past => (
        'Terminé',
        AppColors.surfaceSunken,
        AppColors.textSecondary,
      ),
      _ when waitlisted => ('En attente', AppColors.navyTint, AppColors.navy),
      _ when course.isFull => ('Complet', AppColors.errorBg, AppColors.error),
      _ when course.spotsLeft <= 3 => (
        '${course.spotsLeft} place${course.spotsLeft > 1 ? 's' : ''}',
        AppColors.warningBg,
        AppColors.warning,
      ),
      _ => ('${course.spotsLeft} places', AppColors.navyTint, AppColors.navy),
    };

    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppDimens.radiusPill),
      ),
      child: Text(
        text,
        style: AppTextStyles.caption.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}
