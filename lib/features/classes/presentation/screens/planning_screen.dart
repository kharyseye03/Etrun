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

/// Planning : les cours de la salle jour par jour sur 7 jours, ou mes
/// réservations (onglet « Mes réservations »).
class PlanningScreen extends ConsumerStatefulWidget {
  const PlanningScreen({super.key});

  @override
  ConsumerState<PlanningScreen> createState() => _PlanningScreenState();
}

class _PlanningScreenState extends ConsumerState<PlanningScreen> {
  final _today = DateUtils.dateOnly(DateTime.now());
  late DateTime _day = _today;
  bool _mine = false;

  @override
  Widget build(BuildContext context) {
    final gym = ref.watch(selectedGymProvider);
    final classes = ref.watch(classesForDayProvider(_day));
    final bookings = ref.watch(bookingsProvider);
    final mine = ref.watch(myBookingsProvider);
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
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.screenPadding,
              ),
              child: _Segment(
                mine: _mine,
                count: mine.length,
                onChanged: (v) => setState(() => _mine = v),
              ),
            ),
            const SizedBox(height: AppDimens.md),
            if (_mine)
              Expanded(
                child: _MyBookings(
                  classes: mine,
                  bookings: bookings,
                  today: _today,
                  onBrowse: () => setState(() => _mine = false),
                ),
              )
            else ...[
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
          ],
        ),
      ),
    );
  }
}

/// « Cours | Mes réservations », pastille navy sous l'onglet actif.
class _Segment extends StatelessWidget {
  const _Segment({
    required this.mine,
    required this.count,
    required this.onChanged,
  });

  final bool mine;
  final int count;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget tab(String label, bool value) {
      final on = mine == value;
      return Expanded(
        child: Semantics(
          button: true,
          selected: on,
          child: Pressable(
            onTap: () => onChanged(value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: on ? AppColors.navy : Colors.transparent,
                borderRadius: BorderRadius.circular(AppDimens.radiusPill),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.button.copyWith(
                        fontSize: 14,
                        color: on ? AppColors.cloud : AppColors.textSecondary,
                      ),
                    ),
                  ),
                  if (value && count > 0) ...[
                    const SizedBox(width: 6),
                    Container(
                      constraints: const BoxConstraints(minWidth: 20),
                      height: 20,
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                      child: Text(
                        '$count',
                        style: AppTextStyles.caption.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onAccent,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceSunken,
        borderRadius: BorderRadius.circular(AppDimens.radiusPill),
      ),
      child: Row(
        children: [tab('Cours', false), tab('Mes réservations', true)],
      ),
    );
  }
}

/// Mes cours réservés ou en attente, regroupés par jour.
class _MyBookings extends StatelessWidget {
  const _MyBookings({
    required this.classes,
    required this.bookings,
    required this.today,
    required this.onBrowse,
  });

  final List<GymClass> classes;
  final BookingsState bookings;
  final DateTime today;
  final VoidCallback onBrowse;

  static final _date = DateFormat('EEEE d MMMM', 'fr_FR');

  String _dayLabel(DateTime d) {
    final diff = DateUtils.dateOnly(d).difference(today).inDays;
    if (diff == 0) return "Aujourd'hui";
    if (diff == 1) return 'Demain';
    final s = _date.format(d);
    return s[0].toUpperCase() + s.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    if (classes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimens.xl,
            AppDimens.xl,
            AppDimens.xl,
            130,
          ),
          child: EmptyState(
            icon: Icons.event_available_rounded,
            title: 'Aucune réservation',
            message: 'Réserve un cours et il apparaîtra ici.',
            actionLabel: 'Voir les cours',
            onAction: onBrowse,
          ),
        ),
      );
    }

    final now = DateTime.now();
    final children = <Widget>[];
    DateTime? lastDay;
    for (final c in classes) {
      final day = DateUtils.dateOnly(c.startsAt);
      if (day != lastDay) {
        lastDay = day;
        children.add(
          Padding(
            padding: EdgeInsets.only(
              top: children.isEmpty ? 0 : AppDimens.lg,
              bottom: AppDimens.sm,
            ),
            child: Text(_dayLabel(day), style: AppTextStyles.cardTitle),
          ),
        );
      } else {
        children.add(const SizedBox(height: AppDimens.sm + 2));
      }
      children.add(
        _ClassRow(
          course: c,
          past: c.endsAt.isBefore(now),
          booked: bookings.booked.contains(c.id),
          waitlisted: bookings.waitlisted.contains(c.id),
          onTap: () => context.push(RoutePaths.classDetail, extra: c),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.screenPadding,
        AppDimens.sm,
        AppDimens.screenPadding,
        130,
      ),
      children: children
          .animate(interval: 30.ms)
          .fadeIn(duration: 300.ms)
          .slideY(begin: 0.06),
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
                    color: on ? AppColors.accent : AppColors.border,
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
      _ when waitlisted => (
        'En attente',
        AppColors.navyTint,
        AppColors.textPrimary,
      ),
      _ when course.isFull => ('Complet', AppColors.errorBg, AppColors.error),
      _ when course.spotsLeft <= 3 => (
        '${course.spotsLeft} place${course.spotsLeft > 1 ? 's' : ''}',
        AppColors.warningBg,
        AppColors.warning,
      ),
      _ => (
        '${course.spotsLeft} places',
        AppColors.navyTint,
        AppColors.textPrimary,
      ),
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
