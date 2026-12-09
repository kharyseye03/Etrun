import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/constants.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../../core/router/app_router.dart';
import '../../../classes/data/models/gym_class.dart';

/// Prochain cours réservé : tuile horaire, détails et « dans 2 h 45 ».
class NextClassCard extends StatefulWidget {
  const NextClassCard({super.key, required this.upcoming});

  final GymClass upcoming;

  @override
  State<NextClassCard> createState() => _NextClassCardState();
}

class _NextClassCardState extends State<NextClassCard> {
  late final Timer _timer;

  static final _hour = DateFormat('HH:mm', 'fr_FR');
  static final _weekday = DateFormat('EEE', 'fr_FR');

  @override
  void initState() {
    super.initState();
    // Le compte à rebours est à la minute : inutile de rafraîchir plus.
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

  String _countdown(Duration left) {
    if (left.inMinutes < 1) return 'maintenant';
    if (left.inHours < 1) return 'dans ${left.inMinutes} min';
    if (left.inHours < 24) {
      final m = left.inMinutes.remainder(60).toString().padLeft(2, '0');
      return 'dans ${left.inHours} h $m';
    }
    final days = left.inDays;
    return days == 1 ? 'demain' : 'dans $days jours';
  }

  String _day(DateTime start, DateTime now) {
    final today = DateUtils.dateOnly(now);
    final day = DateUtils.dateOnly(start);
    if (day == today) return 'AUJ.';
    if (day == today.add(const Duration(days: 1))) return 'DEM.';
    return _weekday.format(start).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.upcoming;
    final now = DateTime.now();
    final left = c.startsAt.difference(now);

    return EtCard(
      onTap: () => context.push(RoutePaths.classDetail, extra: c),
      radius: 22,
      padding: const EdgeInsets.all(AppDimens.lg),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 62,
            decoration: BoxDecoration(
              color: AppColors.navyTint,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _day(c.startsAt, now),
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  _hour.format(c.startsAt),
                  style: AppTextStyles.cardTitle.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mon prochain cours',
                  style: AppTextStyles.caption.copyWith(fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  c.name,
                  style: AppTextStyles.cardTitle.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${c.studio} · ${c.coach} · ${c.durationMinutes} min',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppDimens.sm),
          Container(
            height: 28,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: AppColors.accentTint,
              borderRadius: BorderRadius.circular(AppDimens.radiusPill),
            ),
            alignment: Alignment.center,
            child: Text(
              _countdown(left),
              style: AppTextStyles.caption.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
