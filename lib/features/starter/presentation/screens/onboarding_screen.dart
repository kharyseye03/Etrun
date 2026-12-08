import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/widgets.dart';
import '../widgets/glass.dart';

typedef _Slide = ({String image, String lead, String keyword, String body});

const List<_Slide> _slides = [
  (
    image: 'assets/images/onboarding/onboarding_1.png',
    lead: 'Entre à la salle',
    keyword: 'en un scan.',
    body: 'Ton QR fait office de carte de membre. Plus besoin de badge.',
  ),
  (
    image: 'assets/images/onboarding/onboarding_2.png',
    lead: 'Réserve tes cours',
    keyword: 'en un geste.',
    body:
        'Le planning de ta salle, les places en direct, la liste d\'attente '
        'si c\'est complet.',
  ),
  (
    image: 'assets/images/onboarding/onboarding_3.png',
    lead: 'Suis ta',
    keyword: 'progression.',
    body: 'Séances, objectifs et mesures : tout au même endroit.',
  ),
];

/// Premier lancement : 3 écrans photo, puis Créer un compte / Se connecter.
///
/// Écran photo : il garde le navy et le texte clair quel que soit le
/// thème de l'app.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pages = PageController();
  int _index = 0;

  bool get _isLast => _index == _slides.length - 1;

  void _goTo(int page) => _pages.animateToPage(
    page,
    duration: const Duration(milliseconds: 450),
    curve: Curves.easeOutCubic,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Les photos sont lourdes : on les charge d'avance pour un swipe fluide.
    for (final s in _slides) {
      precacheImage(AssetImage(s.image), context);
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_index];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Le haut des photos est clair : icônes de la barre d'état sombres.
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.navy,
        body: Stack(
          children: [
            PageView.builder(
              controller: _pages,
              itemCount: _slides.length,
              onPageChanged: (i) {
                HapticFeedback.selectionClick();
                setState(() => _index = i);
              },
              itemBuilder: (_, i) =>
                  Image.asset(
                    _slides[i].image,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ).animate().scaleXY(
                    begin: 1.06,
                    end: 1,
                    duration: 900.ms,
                    curve: Curves.easeOutCubic,
                  ),
            ),

            // Renforce le navy du bas des photos, sous le texte.
            const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x001F3B53),
                      Color(0xE61F3B53),
                      AppColors.navy,
                    ],
                    stops: [0.45, 0.72, 1],
                  ),
                ),
                child: SizedBox.expand(),
              ),
            ),

            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimens.xl,
                  AppDimens.md,
                  AppDimens.xl,
                  AppDimens.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _TopBar(
                      index: _index,
                      count: _slides.length,
                      onSkip: _isLast ? null : () => _goTo(_slides.length - 1),
                    ),
                    const Spacer(),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      child: _SlideText(key: ValueKey(_index), slide: slide),
                    ),
                    const SizedBox(height: AppDimens.xl),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _isLast
                          ? const _FinalActions(key: ValueKey('final'))
                          : _NextControls(
                              key: const ValueKey('next'),
                              canGoBack: _index > 0,
                              onBack: () => _goTo(_index - 1),
                              onNext: () => _goTo(_index + 1),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.index, required this.count, this.onSkip});

  final int index;
  final int count;

  /// `null` sur le dernier écran : le bouton disparaît.
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.bolt_rounded, color: AppColors.navy),
        ),
        const SizedBox(width: AppDimens.lg),
        Expanded(
          child: Row(
            children: [
              for (var i = 0; i < count; i++)
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: 3,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: i == index
                          ? AppColors.navy
                          : AppColors.navy.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: AppDimens.lg),
        AnimatedOpacity(
          opacity: onSkip == null ? 0 : 1,
          duration: const Duration(milliseconds: 250),
          child: Pressable(
            onTap: onSkip,
            child: Glass(
              tint: AppColors.navy,
              opacity: 0.55,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.lg,
                  vertical: AppDimens.sm,
                ),
                child: Text(
                  'Passer',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.cloud,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SlideText extends StatelessWidget {
  const _SlideText({super.key, required this.slide});

  final _Slide slide;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '${slide.lead}\n',
                style: const TextStyle(fontWeight: FontWeight.w300),
              ),
              TextSpan(
                text: slide.keyword,
                style: const TextStyle(color: AppColors.accent),
              ),
            ],
          ),
          style: AppTextStyles.headline.copyWith(
            color: AppColors.cloud,
            fontSize: 38,
            letterSpacing: -1.4,
          ),
        ),
        const SizedBox(height: AppDimens.md),
        Text(
          slide.body,
          style: AppTextStyles.body.copyWith(
            color: AppColors.cloud.withValues(alpha: 0.78),
          ),
        ),
      ],
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.15);
  }
}

/// Retour (rond) + Suivant (pilule), en verre.
class _NextControls extends StatelessWidget {
  const _NextControls({
    super.key,
    required this.canGoBack,
    required this.onBack,
    required this.onNext,
  });

  final bool canGoBack;
  final VoidCallback onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Sur le premier écran, le retour s'efface et Suivant prend la place.
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          child: canGoBack
              ? Padding(
                  padding: const EdgeInsets.only(right: AppDimens.md),
                  child: Pressable(
                    onTap: onBack,
                    child: const Glass(
                      child: SizedBox.square(
                        dimension: AppDimens.buttonHeight,
                        child: Icon(
                          Icons.arrow_back_rounded,
                          color: AppColors.cloud,
                        ),
                      ),
                    ),
                  ),
                )
              : const SizedBox(height: AppDimens.buttonHeight),
        ),
        Expanded(child: _SlideToNext(onDone: onNext)),
      ],
    );
  }
}

/// Pilule « Suivant » : on fait glisser la pastille lime jusqu'au bout,
/// ou on touche simplement la pilule.
class _SlideToNext extends StatefulWidget {
  const _SlideToNext({required this.onDone});

  final VoidCallback onDone;

  @override
  State<_SlideToNext> createState() => _SlideToNextState();
}

class _SlideToNextState extends State<_SlideToNext> {
  static const _knob = 44.0;
  static const _pad = 6.0;

  double _dx = 0;
  bool _dragging = false;

  void _release(double max) {
    // Au-delà de 60 % de la course, on valide ; sinon la pastille revient.
    if (_dx > max * 0.6) {
      HapticFeedback.mediumImpact();
      widget.onDone();
    }
    setState(() {
      _dx = 0;
      _dragging = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, constraints) {
        final max = constraints.maxWidth - _knob - _pad * 2;
        final progress = max <= 0 ? 0.0 : (_dx / max).clamp(0.0, 1.0);

        return GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            widget.onDone();
          },
          onHorizontalDragStart: (_) => setState(() => _dragging = true),
          onHorizontalDragUpdate: (d) =>
              setState(() => _dx = (_dx + d.delta.dx).clamp(0.0, max)),
          onHorizontalDragEnd: (_) => _release(max),
          onHorizontalDragCancel: () => _release(max),
          child: Glass(
            child: SizedBox(
              height: AppDimens.buttonHeight,
              child: Stack(
                children: [
                  // Le libellé s'efface à mesure que la pastille avance.
                  Positioned.fill(
                    child: Opacity(
                      opacity: 1 - progress * 0.85,
                      child: Row(
                        children: [
                          const SizedBox(
                            width: _knob + _pad * 2 + AppDimens.sm,
                          ),
                          Text(
                            'Suivant',
                            style: AppTextStyles.button.copyWith(
                              color: AppColors.cloud,
                            ),
                          ),
                          const Spacer(),
                          const Icon(
                                Icons.keyboard_double_arrow_right_rounded,
                                color: AppColors.accent,
                              )
                              .animate(onPlay: (c) => c.repeat(reverse: true))
                              .slideX(end: 0.3, duration: 700.ms),
                          const SizedBox(width: AppDimens.lg),
                        ],
                      ),
                    ),
                  ),
                  AnimatedPositioned(
                    duration: _dragging
                        ? Duration.zero
                        : const Duration(milliseconds: 250),
                    curve: Curves.easeOutBack,
                    left: _pad + _dx,
                    top: _pad,
                    child: Container(
                      width: _knob,
                      height: _knob,
                      decoration: const BoxDecoration(
                        color: AppColors.accent,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_forward_rounded,
                        color: AppColors.navy,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FinalActions extends StatelessWidget {
  const _FinalActions({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        EtButton.accent(
          label: 'Créer un compte',
          icon: Icons.arrow_forward_rounded,
          onPressed: () => context.push(RoutePaths.register),
        ),
        const SizedBox(height: AppDimens.md),
        Pressable(
          onTap: () => context.push(RoutePaths.login),
          child: Glass(
            child: SizedBox(
              height: AppDimens.buttonHeight,
              width: double.infinity,
              child: Center(
                child: Text(
                  'Se connecter',
                  style: AppTextStyles.button.copyWith(color: AppColors.cloud),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
