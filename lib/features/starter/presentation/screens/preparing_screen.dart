import 'dart:async';

import 'package:flutter/material.dart';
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

  @override
  void initState() {
    super.initState();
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
              Lottie.asset(
                'assets/anim/preparing.json',
                width: 220,
                height: 220,
                fit: BoxFit.contain,
              ),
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
