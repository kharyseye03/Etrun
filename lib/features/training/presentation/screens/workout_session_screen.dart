import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/widgets.dart';
import '../providers/training_providers.dart';

/// Séance en cours : chrono, exercice du moment série par série, repos
/// entre les exercices, puis l'écran de fin.
class WorkoutSessionScreen extends ConsumerStatefulWidget {
  const WorkoutSessionScreen({super.key, required this.workout});

  final Workout workout;

  @override
  ConsumerState<WorkoutSessionScreen> createState() =>
      _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends ConsumerState<WorkoutSessionScreen> {
  static const _restSeconds = 60;

  late final List<Move> _moves = movesFor(
    ref.read(memberProfileProvider)?.goal ?? 3,
    widget.workout,
  );
  final _clock = Stopwatch()..start();
  late final Timer _tick;

  int _move = 0;
  int _set = 0;
  int _setsDone = 0;

  /// Secondes de repos restantes, `null` hors repos.
  int? _rest;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        if (_rest != null) _rest = _rest! > 1 ? _rest! - 1 : null;
      });
    });
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  void _setDone() {
    HapticFeedback.lightImpact();
    setState(() {
      _setsDone++;
      if (_set < _moves[_move].sets - 1) {
        _set++;
        return;
      }
      if (_move == _moves.length - 1) {
        _finish();
        return;
      }
      _move++;
      _set = 0;
      _rest = _restSeconds;
    });
  }

  void _finish() {
    _clock.stop();
    _tick.cancel();
    _finished = true;
    ref
        .read(workoutHistoryProvider.notifier)
        .update(
          (all) => [
            (
              name: widget.workout.name,
              date: DateTime.now(),
              duration: _clock.elapsed,
              exercises: _moves.length,
              sets: _setsDone,
            ),
            ...all,
          ],
        );
  }

  Future<void> _quit() async {
    final quit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Arrêter la séance ?'),
        content: const Text('Ta progression de cette séance sera perdue.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Continuer'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Arrêter'),
          ),
        ],
      ),
    );
    if (quit == true && mounted) context.pop();
  }

  String _mmss(Duration d) =>
      '${d.inMinutes.toString().padLeft(2, '0')}:'
      '${d.inSeconds.remainder(60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      return _Done(
        workout: widget.workout,
        duration: _clock.elapsed,
        exercises: _moves.length,
        sets: _setsDone,
      );
    }

    final move = _moves[_move];
    final totalSets = _moves.fold(0, (n, m) => n + m.sets);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _quit();
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimens.screenPadding,
              AppDimens.md,
              AppDimens.screenPadding,
              AppDimens.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    EtBackButton(onTap: _quit),
                    const SizedBox(width: AppDimens.md),
                    Expanded(
                      child: Text(
                        widget.workout.name,
                        style: AppTextStyles.cardTitle,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      _mmss(_clock.elapsed),
                      style: AppTextStyles.data.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimens.lg),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: _setsDone / totalSets,
                    minHeight: 6,
                    backgroundColor: AppColors.surfaceSunken,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: AppDimens.sm),
                Text(
                  'Exercice ${_move + 1} sur ${_moves.length}',
                  style: AppTextStyles.caption,
                ),
                const SizedBox(height: AppDimens.lg),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _rest != null
                      ? _RestCard(
                          key: const ValueKey('rest'),
                          seconds: _rest!,
                          next: move,
                          onSkip: () => setState(() => _rest = null),
                        )
                      : _MoveCard(
                          key: ValueKey('$_move-$_set'),
                          move: move,
                          set: _set,
                        ),
                ),
                const SizedBox(height: AppDimens.xl),
                if (_move < _moves.length - 1) ...[
                  Text('Ensuite', style: AppTextStyles.title),
                  const SizedBox(height: AppDimens.sm),
                ],
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      for (final m in _moves.skip(_move + 1))
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.radio_button_unchecked_rounded,
                                size: 18,
                                color: AppColors.textHint,
                              ),
                              const SizedBox(width: AppDimens.md),
                              Expanded(
                                child: Text(m.name, style: AppTextStyles.body),
                              ),
                              Text(
                                '${m.sets} × ${m.reps}',
                                style: AppTextStyles.caption,
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                if (_rest == null)
                  EtButton(
                    label: _move == _moves.length - 1 && _set == move.sets - 1
                        ? 'Terminer la séance'
                        : 'Série faite',
                    icon: Icons.check_rounded,
                    onPressed: _setDone,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// L'exercice du moment, en grand sur fond navy.
class _MoveCard extends StatelessWidget {
  const _MoveCard({super.key, required this.move, required this.set});

  final Move move;
  final int set;

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.cloud.withValues(alpha: 0.7);
    return EtCard(
      color: AppColors.navy,
      radius: AppDimens.radiusLg,
      padding: const EdgeInsets.all(AppDimens.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SÉRIE ${set + 1} SUR ${move.sets}',
            style: AppTextStyles.badge.copyWith(color: muted),
          ),
          const SizedBox(height: AppDimens.sm),
          Text(
            move.name,
            style: AppTextStyles.headline.copyWith(
              color: AppColors.cloud,
              fontSize: 26,
            ),
          ),
          const SizedBox(height: AppDimens.lg),
          Row(
            children: [
              Text(
                move.reps,
                style: AppTextStyles.display.copyWith(color: AppColors.accent),
              ),
              const SizedBox(width: AppDimens.sm),
              if (int.tryParse(move.reps) != null)
                Text(
                  'répétitions',
                  style: AppTextStyles.caption.copyWith(color: muted),
                ),
            ],
          ),
          const SizedBox(height: AppDimens.lg),
          Row(
            children: [
              for (var i = 0; i < move.sets; i++)
                Expanded(
                  child: Container(
                    height: 6,
                    margin: EdgeInsets.only(right: i < move.sets - 1 ? 6 : 0),
                    decoration: BoxDecoration(
                      color: i < set
                          ? AppColors.accent
                          : AppColors.cloud.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(3),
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

/// Repos entre deux exercices, avec l'exercice suivant.
class _RestCard extends StatelessWidget {
  const _RestCard({
    super.key,
    required this.seconds,
    required this.next,
    required this.onSkip,
  });

  final int seconds;
  final Move next;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return EtCard(
      color: AppColors.accentTint,
      radius: AppDimens.radiusLg,
      padding: const EdgeInsets.all(AppDimens.xl),
      child: Column(
        children: [
          Text(
            'REPOS',
            style: AppTextStyles.badge.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppDimens.sm),
          ProgressRing(
            value: seconds / _WorkoutSessionScreenState._restSeconds,
            size: 120,
            stroke: 9,
            child: Text(
              '0:${seconds.toString().padLeft(2, '0')}',
              style: AppTextStyles.display.copyWith(fontSize: 32),
            ),
          ),
          const SizedBox(height: AppDimens.md),
          Text(
            'Ensuite : ${next.name} · ${next.sets} × ${next.reps}',
            textAlign: TextAlign.center,
            style: AppTextStyles.body,
          ),
          const SizedBox(height: AppDimens.md),
          EtButton.secondary(label: 'Passer le repos', onPressed: onSkip),
        ],
      ),
    );
  }
}

/// Fin de séance : navy, coche lime animée et récap.
class _Done extends StatelessWidget {
  const _Done({
    required this.workout,
    required this.duration,
    required this.exercises,
    required this.sets,
  });

  final Workout workout;
  final Duration duration;
  final int exercises;
  final int sets;

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.cloud.withValues(alpha: 0.7);
    final minutes = duration.inMinutes;
    Widget stat(String value, String label) => Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: AppTextStyles.display.copyWith(
              color: AppColors.cloud,
              fontSize: 30,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyles.caption.copyWith(color: muted)),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.navy,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.xl),
          child: Column(
            children: [
              const Spacer(),
              Container(
                    width: 96,
                    height: 96,
                    decoration: const BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 52,
                      color: AppColors.navy,
                    ),
                  )
                  .animate()
                  .scale(
                    begin: const Offset(0.4, 0.4),
                    duration: 500.ms,
                    curve: Curves.easeOutBack,
                  )
                  .fadeIn(),
              const SizedBox(height: AppDimens.xl),
              Text(
                'Séance terminée !',
                style: AppTextStyles.headline.copyWith(
                  color: AppColors.cloud,
                  fontSize: 28,
                ),
              ).animate().fadeIn(delay: 200.ms),
              const SizedBox(height: AppDimens.sm),
              Text(
                workout.name,
                style: AppTextStyles.body.copyWith(color: muted),
              ).animate().fadeIn(delay: 300.ms),
              const SizedBox(height: AppDimens.xxl),
              Row(
                children: [
                  stat(minutes < 1 ? '<1' : '$minutes', 'minutes'),
                  stat('$exercises', 'exercices'),
                  stat('$sets', 'séries'),
                ],
              ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2),
              const Spacer(),
              EtButton.accent(
                label: 'Terminer',
                onPressed: () => context.go(RoutePaths.training),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
