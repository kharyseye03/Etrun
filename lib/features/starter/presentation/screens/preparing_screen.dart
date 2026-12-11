import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/router/app_router.dart';

/// Court temps de préparation après avoir rejoint une enseigne (ou l'avoir
/// remise à « Plus tard »), avant d'arriver sur le Home.
///
/// L'animation Lottie boucle pendant ~2,6 s, puis on bascule sur l'Accueil.
class PreparingScreen extends StatefulWidget {
  const PreparingScreen({super.key});

  @override
  State<PreparingScreen> createState() => _PreparingScreenState();
}

class _PreparingScreenState extends State<PreparingScreen> {
  final _timers = <Timer>[];

  /// Passe à vrai à mi-parcours pour faire évoluer le message.
  bool _almostReady = false;

  /// shortcut: reste sur l'écran pour juger l'animation, sans passer à
  /// l'Accueil. Repasser à `false` une fois validée.
  static const _review = false;

  @override
  void initState() {
    super.initState();
    if (_review) return;
    _timers.add(
      Timer(const Duration(milliseconds: 1300), () {
        if (mounted) setState(() => _almostReady = true);
      }),
    );
    _timers.add(
      Timer(const Duration(milliseconds: 2600), () {
        if (mounted) context.go(RoutePaths.home);
      }),
    );
  }

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _Runner(size: 220),
              const SizedBox(height: AppDimens.lg),
              Text(
                'On prépare ton espace',
                style: AppTextStyles.headline.copyWith(fontSize: 22),
              ),
              const SizedBox(height: AppDimens.sm),
              Text(
                _almostReady ? 'C\'est presque prêt…' : 'On installe ta salle…',
                style: AppTextStyles.caption.copyWith(fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _anim = 'assets/anim/preparing.json';

/// Le coureur (lime dans le fichier) recoloré en navy, posé sur un halo
/// lime qui respire et des ondes lime qui partent comme une impulsion.
class _Runner extends StatelessWidget {
  const _Runner({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (final delay in [0, 900])
            Container(
                  width: size * 0.7,
                  height: size * 0.7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.accent, width: 3),
                  ),
                )
                .animate(delay: delay.ms, onPlay: (c) => c.repeat())
                .scale(
                  begin: const Offset(0.7, 0.7),
                  end: const Offset(1.4, 1.4),
                  duration: 1800.ms,
                  curve: Curves.easeOutCubic,
                )
                .fadeOut(duration: 1800.ms),
          Container(
                width: size * 0.72,
                height: size * 0.72,
                decoration: const BoxDecoration(
                  color: AppColors.accentTint,
                  shape: BoxShape.circle,
                ),
              )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scale(
                begin: const Offset(0.92, 0.92),
                end: const Offset(1.04, 1.04),
                duration: 900.ms,
                curve: Curves.easeInOut,
              ),
          Lottie.asset(
            _anim,
            width: size * 0.62,
            height: size * 0.62,
            fit: BoxFit.contain,
            delegates: LottieDelegates(
              values: [
                ValueDelegate.color(const ['**'], value: AppColors.navy),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
