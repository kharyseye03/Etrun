import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../training/presentation/providers/training_providers.dart';
import '../widgets/setup_widgets.dart';

const _sexes = [
  (label: 'Homme', icon: Icons.male_rounded),
  (label: 'Femme', icon: Icons.female_rounded),
  (label: 'Je préfère ne pas le dire', icon: null),
];

/// Première visite de l'onglet Entraînement : qui tu es, ton objectif,
/// ton rythme. Rouvert depuis « Mettre à jour » avec les réponses déjà là.
///
/// D'abord le profil (sexe, âge, taille, poids), sans lequel un objectif
/// n'a pas de sens, puis l'objectif et la fréquence. « Passer » ramène à
/// l'onglet sans rien enregistrer.
class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  static const _steps = 7;

  final _pages = PageController();
  int _step = 0;

  int? _sex;
  int _birthYear = 1995;
  int _height = 170;
  double _weight = 70;

  /// Poids visé ; tant qu'il n'est pas choisi, on part du poids actuel.
  double? _target;
  int? _goal;
  final Set<int> _days = {};

  bool get _loading => _step == _steps;

  String get _section => switch (_step) {
    < 4 => 'À propos de toi',
    4 || 5 => 'Ton objectif',
    _ => 'Ton rythme',
  };

  bool get _canContinue => switch (_step) {
    0 => _sex != null,
    4 => _goal != null,
    6 => _days.isNotEmpty,
    _ => true,
  };

  void _goTo(int step) {
    setState(() => _step = step);
    // Après la frame : en arrivant au loader, l'en-tête disparaît et le
    // redimensionnement du PageView couperait l'animation.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _pages.animateToPage(
        step,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    final p = ref.read(memberProfileProvider);
    if (p != null) {
      _sex = p.sex;
      _birthYear = p.birthYear;
      _height = p.height;
      _weight = p.weight;
      _target = p.targetWeight;
      _goal = p.goal;
      _days.addAll(p.days);
    }
  }

  void _skip() => context.go(RoutePaths.training);

  void _save() {
    ref.read(memberProfileProvider.notifier).state = MemberProfile(
      sex: _sex,
      birthYear: _birthYear,
      height: _height,
      weight: _weight,
      targetWeight: _target ?? _weight,
      goal: _goal!,
      days: _days.toList(),
    );
    context.go(RoutePaths.training);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final thisYear = DateTime.now().year;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimens.xl,
            AppDimens.md,
            AppDimens.xl,
            AppDimens.xl,
          ),
          child: Column(
            children: [
              if (!_loading) ...[
                _Header(
                  section: _section,
                  onBack: _step > 0 ? () => _goTo(_step - 1) : null,
                  onSkip: _skip,
                ),
                const SizedBox(height: AppDimens.lg),
                StepProgress(current: _step, count: _steps),
                const SizedBox(height: AppDimens.xl),
              ],
              Expanded(
                // Clé : sinon le PageView est recréé quand l'en-tête disparaît.
                key: const ValueKey('pages'),
                child: PageView(
                  controller: _pages,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _Question(
                      step: 0,
                      title: 'Tu es…',
                      helper: 'Pour adapter tes objectifs et tes séances.',
                      child: Column(
                        children: [
                          for (final (i, s) in _sexes.indexed) ...[
                            if (i > 0) const SizedBox(height: AppDimens.md),
                            OptionCard(
                              title: s.label,
                              icon: s.icon,
                              selected: _sex == i,
                              onTap: () => setState(() => _sex = i),
                            ),
                          ],
                        ],
                      ),
                    ),
                    _Question(
                      step: 1,
                      title: 'Ton année de naissance',
                      helper: 'Ton âge nous aide à doser l\'intensité.',
                      child: NumberWheel(
                        min: thisYear - 90,
                        max: thisYear - 14,
                        value: _birthYear,
                        onChanged: (v) => setState(() => _birthYear = v),
                      ),
                    ),
                    _Question(
                      step: 2,
                      title: 'Quelle est ta taille ?',
                      helper:
                          'Elle reste privée et sert à suivre ta progression.',
                      child: NumberWheel(
                        min: 120,
                        max: 220,
                        unit: 'cm',
                        value: _height,
                        onChanged: (v) => setState(() => _height = v),
                      ),
                    ),
                    _Question(
                      step: 3,
                      title: 'Quel est ton poids actuel ?',
                      helper:
                          'Il reste privé. Tu pourras le mettre à jour '
                          'quand tu veux.',
                      child: WeightRuler(
                        value: _weight,
                        onChanged: (v) => setState(() => _weight = v),
                      ),
                    ),
                    _Question(
                      step: 4,
                      title: 'Quel est ton objectif principal ?',
                      helper: 'Il n\'y a pas de mauvaise réponse.',
                      child: Column(
                        children: [
                          for (final (i, goal) in trainingGoals.indexed) ...[
                            if (i > 0) const SizedBox(height: AppDimens.md),
                            OptionCard(
                              title: goal.title,
                              subtitle: goal.subtitle,
                              selected: _goal == i,
                              onTap: () => setState(() => _goal = i),
                            ),
                          ],
                        ],
                      ),
                    ),
                    _Question(
                      step: 5,
                      title: 'Quel poids vises-tu ?',
                      helper:
                          "Ton cap. On suivra l'écart avec ton poids actuel.",
                      child: WeightRuler(
                        value: _target ?? _weight,
                        onChanged: (v) => setState(() => _target = v),
                      ),
                    ),
                    _Question(
                      step: 6,
                      title: 'Quels jours peux-tu venir ?',
                      helper: 'Mieux vaut être régulier qu\'ambitieux.',
                      child: Column(
                        children: [
                          DayPicker(
                            selected: _days,
                            onToggle: (d) => setState(
                              () => _days.contains(d)
                                  ? _days.remove(d)
                                  : _days.add(d),
                            ),
                          ),
                          const SizedBox(height: AppDimens.lg),
                          EtCard(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppDimens.xl,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                AnimatedCounter(
                                  value: _days.length,
                                  duration: const Duration(milliseconds: 300),
                                  style: AppTextStyles.display,
                                ),
                                const SizedBox(width: AppDimens.sm),
                                Text(
                                  _days.length > 1
                                      ? 'jours par semaine'
                                      : 'jour par semaine',
                                  style: AppTextStyles.cardTitle,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppDimens.md),
                          Text(
                            _days.isEmpty
                                ? 'Choisis au moins un jour'
                                : _days.length > 5
                                ? 'Pense aussi à te reposer.'
                                : 'Parfait, on s\'adapte à ton rythme.',
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                    ),
                    _Preparing(onDone: _save),
                  ],
                ),
              ),
              if (!_loading) ...[
                const SizedBox(height: AppDimens.lg),
                EtButton(
                  label: _step == _steps - 1 ? 'Terminer' : 'Continuer',
                  onPressed: _canContinue ? () => _goTo(_step + 1) : null,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Retour · nom de la section · Passer.
class _Header extends StatelessWidget {
  const _Header({required this.section, required this.onSkip, this.onBack});

  final String section;
  final VoidCallback onSkip;

  /// `null` sur la première question.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          SizedBox(
            width: 72,
            child: Align(
              alignment: Alignment.centerLeft,
              child: onBack == null ? null : EtBackButton(onTap: onBack),
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Text(
                section,
                key: ValueKey(section),
                textAlign: TextAlign.center,
                style: AppTextStyles.cardTitle,
              ),
            ),
          ),
          SizedBox(
            width: 72,
            child: Align(
              alignment: Alignment.centerRight,
              child: Pressable(
                onTap: onSkip,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppDimens.sm),
                  child: Text(
                    'Passer',
                    style: AppTextStyles.button.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Question extends StatelessWidget {
  const _Question({
    required this.step,
    required this.title,
    required this.helper,
    required this.child,
  });

  final int step;
  final String title;
  final String helper;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children:
          [
                Text(
                  'Étape ${step + 1} sur ${_ProfileSetupScreenState._steps}',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppDimens.sm),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.headline.copyWith(fontSize: 24),
                ),
                const SizedBox(height: AppDimens.sm),
                Text(
                  helper,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.caption.copyWith(fontSize: 14),
                ),
                const SizedBox(height: AppDimens.xl),
                child,
              ]
              .animate(interval: 60.ms)
              .fadeIn(duration: 350.ms)
              .slideY(begin: 0.08, curve: Curves.easeOutCubic),
    );
  }
}

/// « On prépare ton programme » : anneau de 0 à 100 %, puis Entraînement.
class _Preparing extends StatelessWidget {
  const _Preparing({required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 2800),
      curve: Curves.easeInOut,
      onEnd: onDone,
      builder: (_, v, _) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox.square(
            dimension: 180,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: v,
                    strokeWidth: 12,
                    strokeCap: StrokeCap.round,
                    color: AppColors.navy,
                    backgroundColor: AppColors.border,
                  ),
                ),
                Text('${(v * 100).round()} %', style: AppTextStyles.display),
              ],
            ),
          ),
          const SizedBox(height: AppDimens.xxl),
          Text(
            'ON PRÉPARE TON PROGRAMME',
            style: AppTextStyles.badge.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppDimens.sm),
          Text(
            'Quelques secondes…',
            style: AppTextStyles.headline,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimens.sm),
          Text(
            v < 0.35
                ? 'On note ton profil…'
                : v < 0.7
                ? 'On cale ton objectif et tes jours…'
                : 'On compose tes séances…',
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }
}
