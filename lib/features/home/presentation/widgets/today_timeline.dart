import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../classes/data/models/gym_class.dart';

/// Cours du jour en frise : le prochain à venir ressort en carte navy,
/// les suivants en lignes simples reliées par un trait.
class TodayTimeline extends StatefulWidget {
  const TodayTimeline({super.key, required this.classes});

  /// Triés par heure de début.
  final List<GymClass> classes;

  @override
  State<TodayTimeline> createState() => _TodayTimelineState();
}

class _TodayTimelineState extends State<TodayTimeline> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    // Compte à rebours à la minute : inutile de rafraîchir plus souvent.
    _timer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final next = widget.classes.indexWhere((c) => c.startsAt.isAfter(now));

    return Column(
      children: [
        for (final (i, course) in widget.classes.indexed)
          _Step(
            highlighted: i == next,
            last: i == widget.classes.length - 1,
            child: Pressable(
              onTap: () => context.push(RoutePaths.classDetail, extra: course),
              child: i == next
                  ? _NextCard(
                      course: course,
                      left: course.startsAt.difference(now),
                    )
                  : _Row(course: course),
            ),
          ),
      ],
    );
  }
}

/// Une étape de la frise : point et trait à gauche, contenu à droite.
class _Step extends StatelessWidget {
  const _Step({
    required this.highlighted,
    required this.last,
    required this.child,
  });

  final bool highlighted;
  final bool last;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 14,
            child: Column(
              children: [
                SizedBox(height: highlighted ? 30 : 22),
                Container(
                  width: highlighted ? 14 : 12,
                  height: highlighted ? 14 : 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: highlighted ? AppColors.accent : AppColors.surface,
                    border: Border.all(
                      color: AppColors.accent,
                      width: highlighted ? 3 : 2,
                    ),
                  ),
                ),
                if (!last)
                  Expanded(child: Container(width: 2, color: AppColors.border)),
              ],
            ),
          ),
          const SizedBox(width: AppDimens.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 10),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

final _hour = DateFormat('HH:mm', 'fr_FR');

String _spots(int n) => n > 1 ? '$n places' : '$n place';

String _countdown(Duration left) {
  if (left.inMinutes < 1) return 'maintenant';
  if (left.inHours < 1) return 'dans ${left.inMinutes} min';
  final m = left.inMinutes.remainder(60).toString().padLeft(2, '0');
  return 'dans ${left.inHours} h $m';
}

class _NextCard extends StatelessWidget {
  const _NextCard({required this.course, required this.left});

  final GymClass course;
  final Duration left;

  @override
  Widget build(BuildContext context) {
    final spots = course.spotsLeft;
    final onNavy = AppTextStyles.cardTitle.copyWith(color: AppColors.cloud);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'PROCHAIN · ${_countdown(left)}',
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.cloud.withValues(alpha: 0.8),
                  ),
                ),
              ),
              Container(
                height: 24,
                padding: const EdgeInsets.symmetric(horizontal: 9),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                ),
                child: Text(
                  _spots(spots),
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                _hour.format(course.startsAt),
                style: onNavy.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(width: AppDimens.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.name,
                      style: onNavy.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${course.studio} · ${course.coach} · ${course.durationMinutes} min',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        fontSize: 12,
                        color: AppColors.cloud.withValues(alpha: 0.78),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.course});

  final GymClass course;

  @override
  Widget build(BuildContext context) {
    final spots = course.spotsLeft;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: Text(
              _hour.format(course.startsAt),
              style: AppTextStyles.cardTitle.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: AppDimens.md),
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
                  '${course.coach} · ${course.durationMinutes} min',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            _spots(spots),
            style: AppTextStyles.caption.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
