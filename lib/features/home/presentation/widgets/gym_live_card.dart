import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/constants/constants.dart';

/// La salle en ce moment : affluence, horaires et barres heure par heure
/// (heures passées en gris, heure actuelle en lime, à venir en navy).
class GymLiveCard extends StatefulWidget {
  const GymLiveCard({
    super.key,
    required this.opensAt,
    required this.closesAt,
    required this.hourly,
  });

  final int opensAt;
  final int closesAt;

  /// Affluence de 0 à 100, une valeur par heure de [opensAt] à [closesAt].
  final List<int> hourly;

  @override
  State<GymLiveCard> createState() => _GymLiveCardState();
}

class _GymLiveCardState extends State<GymLiveCard> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    // L'heure courante change rarement : une minute suffit.
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  static String _level(int v) => switch (v) {
    < 35 => 'Calme',
    < 60 => 'Modéré',
    < 80 => 'Chargé',
    _ => 'Bondé',
  };

  /// Le bon moment pour venir : maintenant si c'est calme, sinon l'heure
  /// la plus calme encore à venir aujourd'hui, sinon demain.
  String _calmTip(int? now) {
    final h = widget.hourly;
    int quietest(int from) {
      var best = from;
      for (var i = from; i < h.length - 1; i++) {
        if (h[i] < h[best]) best = i;
      }
      return best;
    }

    if (now != null && h[now] < 35) return 'C\'est le bon moment pour venir';
    // La dernière heure ne compte pas : la salle ferme.
    if (now != null && now + 1 < h.length - 1) {
      final i = quietest(now + 1);
      if (h[i] < h[now]) return 'Plus calme vers ${widget.opensAt + i} h';
    }
    // Demain : on évite de conseiller l'ouverture ou la fermeture.
    var best = 2;
    for (var i = 2; i < h.length - 2; i++) {
      if (h[i] < h[best]) best = i;
    }
    return 'Plus calme demain vers ${widget.opensAt + best} h';
  }

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final open = hour >= widget.opensAt && hour <= widget.closesAt;
    final now = open ? hour - widget.opensAt : null;
    final ticks = [
      for (var h = widget.opensAt; h <= widget.closesAt; h += 4) h,
    ];

    return Container(
      padding: const EdgeInsets.all(AppDimens.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Affluence',
                      style: AppTextStyles.caption.copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      now != null ? _level(widget.hourly[now]) : 'Fermé',
                      style: AppTextStyles.cardTitle.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _OpenPill(open: open),
                  const SizedBox(height: 4),
                  Text(
                    open
                        ? 'jusqu\'à ${widget.closesAt} h'
                        : 'ouvre à ${widget.opensAt} h',
                    style: AppTextStyles.caption.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Semantics(
            label: 'Affluence heure par heure',
            child: SizedBox(
              height: 64,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final (i, v) in widget.hourly.indexed) ...[
                    if (i > 0) const SizedBox(width: 4),
                    Expanded(
                      child: _Bar(value: v, index: i, now: now),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final h in ticks)
                Text(
                  '$h h',
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 11,
                    color: AppColors.textHint,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                size: 16,
                color: AppColors.textPrimary,
              ),
              const SizedBox(width: AppDimens.sm),
              Text(
                _calmTip(now),
                style: AppTextStyles.caption.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.value, required this.index, required this.now});

  final int value;
  final int index;

  /// Index de l'heure courante, `null` si la salle est fermée.
  final int? now;

  @override
  Widget build(BuildContext context) {
    final current = index == now;
    final past = now == null || index < now!;

    return FractionallySizedBox(
      heightFactor: (value.clamp(8, 100)) / 100,
      alignment: Alignment.bottomCenter,
      child: Container(
        decoration: BoxDecoration(
          color: current
              ? AppColors.accent
              : past
              ? AppColors.navyTint
              : AppColors.navy,
          borderRadius: BorderRadius.circular(4),
          border: current
              ? Border.all(color: AppColors.accent, width: 2)
              : null,
        ),
      ),
    );
  }
}

class _OpenPill extends StatelessWidget {
  const _OpenPill({required this.open});

  final bool open;

  @override
  Widget build(BuildContext context) {
    final fg = open ? AppColors.success : AppColors.textSecondary;

    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: open ? AppColors.successBg : AppColors.surfaceSunken,
        borderRadius: BorderRadius.circular(AppDimens.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            open ? 'Ouvert' : 'Fermé',
            style: AppTextStyles.caption.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
