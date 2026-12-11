import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/widgets.dart';

/// Lancement : les deux barres blanches du symbole glissent, la barre
/// lime claque au milieu, puis le slogan apparaît.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  // Barre du haut, puis du bas, puis celle du milieu qui claque.
  late final _top = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.5, curve: Curves.easeOutCubic),
  );
  late final _bottom = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.15, 0.65, curve: Curves.easeOutCubic),
  );
  late final _middle = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.55, 1, curve: Curves.easeOutBack),
  );

  @override
  void initState() {
    super.initState();
    // Plus tard : vérifier ici la session enregistrée pour aller
    // directement à l'Accueil.
    // Le compte à rebours ne part qu'une fois le symbole assemblé, pour
    // qu'on ait le temps de le voir même si le premier affichage traîne.
    _controller.forward().whenComplete(() {
      Future.delayed(const Duration(milliseconds: 1700), () {
        if (mounted) context.go(RoutePaths.welcome);
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.ink,
        body: Stack(
          children: [
            Center(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => EtrunMark(
                  height: 56,
                  color: AppColors.inkText,
                  accentColor: AppColors.lime,
                  entry: [_top.value, _middle.value, _bottom.value],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.paddingOf(context).bottom + AppDimens.xl,
              child:
                  Text(
                        'TA SALLE. DANS TA POCHE.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.badge.copyWith(
                          color: AppColors.inkMuted,
                          letterSpacing: 2.5,
                        ),
                      )
                      .animate(delay: 1400.ms)
                      .fadeIn(duration: 600.ms)
                      .slideY(begin: 0.4, curve: Curves.easeOutCubic),
            ),
          ],
        ),
      ),
    );
  }
}
