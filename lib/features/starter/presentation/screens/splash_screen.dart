import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/router/app_router.dart';

/// Lancement : le logo s'allume, une onde part, puis le nom s'écrit.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const _word = 'ETRUN';

  @override
  void initState() {
    super.initState();
    // Plus tard : vérifier ici la session enregistrée pour aller
    // directement à l'Accueil.
    Future.delayed(const Duration(milliseconds: 2400), () {
      if (mounted) context.go(RoutePaths.welcome);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 160,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Deux ondes qui partent du logo, l'une après l'autre.
                  for (final delay in [500, 850])
                    Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                          ),
                        )
                        .animate(delay: delay.ms)
                        .scaleXY(
                          end: 2.2,
                          duration: 1100.ms,
                          curve: Curves.easeOut,
                        )
                        .fadeOut(duration: 1100.ms, curve: Curves.easeIn),
                  Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: const Icon(
                          Icons.bolt_rounded,
                          color: AppColors.onPrimary,
                          size: 44,
                        ),
                      )
                      .animate()
                      .scaleXY(
                        begin: 0.3,
                        duration: 700.ms,
                        curve: Curves.elasticOut,
                      )
                      .fadeIn(duration: 200.ms)
                      .then(delay: 150.ms)
                      .shimmer(
                        duration: 900.ms,
                        color: Colors.white.withValues(alpha: 0.6),
                      ),
                ],
              ),
            ),
            const SizedBox(height: AppDimens.lg),
            // Le nom s'écrit lettre par lettre.
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (i, letter) in _word.split('').indexed)
                  Text(
                        letter,
                        style: AppTextStyles.headline.copyWith(
                          fontSize: 30,
                          letterSpacing: 6,
                        ),
                      )
                      .animate(delay: (700 + 70 * i).ms)
                      .fadeIn(duration: 300.ms)
                      .slideY(begin: 0.5, curve: Curves.easeOutCubic),
              ],
            ),
            const SizedBox(height: AppDimens.sm),
            Text(
              'TA SALLE. DANS TA POCHE.',
              style: AppTextStyles.badge.copyWith(
                color: AppColors.textHint,
                letterSpacing: 2.5,
              ),
            ).animate(delay: 1200.ms).fadeIn(duration: 500.ms),
          ],
        ),
      ),
    );
  }
}
