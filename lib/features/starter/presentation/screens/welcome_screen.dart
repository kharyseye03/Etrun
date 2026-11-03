import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/widgets.dart';
import '../widgets/kinetic_marquee.dart';

/// Premier lancement : Créer un compte / Se connecter.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Sur la photo, les mots ne sont plus qu'une texture : contour fin,
    // presque transparent, pour ne pas se battre avec l'image.
    final outlined = AppTextStyles.headline.copyWith(
      fontSize: 84,
      height: 1,
      letterSpacing: -3,
      foreground: Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = AppColors.textPrimary.withValues(alpha: 0.14),
    );
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Scaffold(
      body: Stack(
        children: [
          // Photo de fond, avec un lent zoom continu.
          Positioned.fill(
            child:
                Image.asset(
                      'assets/images/welcome_bg.png',
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      frameBuilder: (_, child, frame, wasSync) => wasSync
                          ? child
                          : AnimatedOpacity(
                              opacity: frame == null ? 0 : 1,
                              duration: const Duration(milliseconds: 900),
                              child: child,
                            ),
                    )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .scaleXY(
                      begin: 1,
                      end: 1.08,
                      duration: 18.seconds,
                      curve: Curves.easeInOut,
                      alignment: Alignment.topCenter,
                    ),
          ),

          // Voile : assombrit le haut pour le logo, fond la photo dans le
          // noir en bas pour que le texte reste parfaitement lisible.
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x99060606),
                    Color(0x00060606),
                    Color(0x00060606),
                    Color(0xE6060606),
                    AppColors.background,
                  ],
                  stops: [0, 0.18, 0.42, 0.62, 0.74],
                ),
              ),
            ),
          ),

          // Mots géants qui défilent, dans la zone où la photo s'éteint.
          Positioned(
            top: screenHeight * 0.40,
            left: 0,
            right: 0,
            child: Column(
              children: [
                KineticMarquee(text: 'FORCE  CARDIO  HIIT  ', style: outlined),
                KineticMarquee(
                  text: 'YOGA  BOXE  MOBILITÉ  ',
                  style: outlined,
                  reverse: true,
                ),
              ],
            ).animate().fadeIn(delay: 400.ms, duration: 1200.ms),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppDimens.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Wordmark(),
                  const Spacer(),
                  Text.rich(
                        TextSpan(
                          children: [
                            const TextSpan(text: 'Ta salle.\n'),
                            TextSpan(
                              text: 'Dans ta poche.',
                              style: TextStyle(color: AppColors.primaryText),
                            ),
                          ],
                        ),
                        style: AppTextStyles.headline.copyWith(
                          fontSize: 44,
                          letterSpacing: -1.8,
                        ),
                      )
                      .animate()
                      .fadeIn(delay: 300.ms, duration: 600.ms)
                      .slideY(begin: 0.2),
                  const SizedBox(height: AppDimens.md),
                  Text(
                        'Entre avec ton QR, réserve tes cours et suis chaque séance.',
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      )
                      .animate()
                      .fadeIn(delay: 450.ms, duration: 600.ms)
                      .slideY(begin: 0.2),
                  const SizedBox(height: AppDimens.xxl),
                  EtButton(
                    label: 'Créer un compte',
                    icon: Icons.arrow_forward_rounded,
                    onPressed: () => context.push(RoutePaths.register),
                  ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.4),
                  const SizedBox(height: AppDimens.md),
                  EtButton.secondary(
                    label: 'Se connecter',
                    onPressed: () => context.push(RoutePaths.login),
                  ).animate().fadeIn(delay: 700.ms).slideY(begin: 0.4),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.bolt_rounded,
            color: AppColors.onPrimary,
            size: 20,
          ),
        ),
        const SizedBox(width: AppDimens.sm),
        Text(
          'ETRUN',
          style: AppTextStyles.cardTitle.copyWith(letterSpacing: 2),
        ),
      ],
    ).animate().fadeIn(duration: 500.ms).slideX(begin: -0.2);
  }
}
