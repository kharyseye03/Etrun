import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/constants.dart';
import '../../../../shared/widgets/widgets.dart';

/// Barre de progression en segments : on voit où on en est.
class StepProgress extends StatelessWidget {
  const StepProgress({super.key, required this.current, required this.count});

  /// Étape en cours, à partir de 0.
  final int current;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) const SizedBox(width: AppDimens.xs),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: Stack(
                children: [
                  Container(height: 4, color: AppColors.border),
                  // Le segment de l'étape en cours se remplit à l'arrivée.
                  TweenAnimationBuilder<double>(
                    tween: Tween(end: i <= current ? 1 : 0),
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOutCubic,
                    builder: (_, v, _) => FractionallySizedBox(
                      widthFactor: v,
                      child: Container(height: 4, color: AppColors.navy),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Réponse à choisir : bordure navy et coche lime une fois sélectionnée.
class OptionCard extends StatelessWidget {
  const OptionCard({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.icon,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(AppDimens.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(
            color: selected ? AppColors.accent : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: AppColors.textPrimary),
              const SizedBox(width: AppDimens.md),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.cardTitle),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!, style: AppTextStyles.caption),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppDimens.md),
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: selected ? AppColors.navy : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.accent : AppColors.borderRaised,
                ),
              ),
              child: selected
                  ? const Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: AppColors.accent,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// Les 7 jours de la semaine, à cocher.
class DayPicker extends StatelessWidget {
  const DayPicker({super.key, required this.selected, required this.onToggle});

  static const _labels = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

  /// Index des jours choisis, 0 = lundi.
  final Set<int> selected;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < 7; i++) ...[
          if (i > 0) const SizedBox(width: AppDimens.xs + 2),
          Expanded(
            child: Pressable(
              onTap: () => onToggle(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected.contains(i)
                      ? AppColors.navy
                      : AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                  border: Border.all(
                    color: selected.contains(i)
                        ? AppColors.navy
                        : AppColors.border,
                  ),
                ),
                child: Text(
                  _labels[i],
                  style: AppTextStyles.cardTitle.copyWith(
                    color: selected.contains(i)
                        ? AppColors.accent
                        : AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Roulette verticale de nombres entiers (taille, année de naissance…).
class NumberWheel extends StatefulWidget {
  const NumberWheel({
    super.key,
    required this.min,
    required this.max,
    required this.value,
    required this.onChanged,
    this.unit = '',
  });

  final int min;
  final int max;
  final int value;
  final String unit;
  final ValueChanged<int> onChanged;

  @override
  State<NumberWheel> createState() => _NumberWheelState();
}

class _NumberWheelState extends State<NumberWheel> {
  late final _controller = FixedExtentScrollController(
    initialItem: widget.value - widget.min,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final suffix = widget.unit.isEmpty ? '' : ' ${widget.unit}';

    return EtCard(
      padding: EdgeInsets.zero,
      child: SizedBox(
        height: 260,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              height: 52,
              margin: const EdgeInsets.symmetric(horizontal: AppDimens.lg),
              decoration: BoxDecoration(
                color: AppColors.surfaceSunken,
                borderRadius: BorderRadius.circular(AppDimens.radiusPill),
              ),
            ),
            ListWheelScrollView.useDelegate(
              controller: _controller,
              itemExtent: 52,
              diameterRatio: 1.6,
              physics: const FixedExtentScrollPhysics(),
              onSelectedItemChanged: (i) {
                HapticFeedback.selectionClick();
                widget.onChanged(widget.min + i);
              },
              childDelegate: ListWheelChildBuilderDelegate(
                childCount: widget.max - widget.min + 1,
                builder: (_, i) {
                  final n = widget.min + i;
                  final active = n == widget.value;
                  return Center(
                    child: Text(
                      '$n$suffix',
                      style: AppTextStyles.data.copyWith(
                        fontSize: active ? 24 : 18,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                        color: active
                            ? AppColors.textPrimary
                            : AppColors.textHint,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Règle horizontale des poids, au demi-kilo.
class WeightRuler extends StatefulWidget {
  const WeightRuler({super.key, required this.value, required this.onChanged});

  static const min = 30.0;
  static const max = 200.0;
  static const _step = 0.5;

  final double value;
  final ValueChanged<double> onChanged;

  @override
  State<WeightRuler> createState() => _WeightRulerState();
}

class _WeightRulerState extends State<WeightRuler> {
  late final _controller = FixedExtentScrollController(
    initialItem: ((widget.value - WeightRuler.min) / WeightRuler._step).round(),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count =
        ((WeightRuler.max - WeightRuler.min) / WeightRuler._step).round() + 1;

    return EtCard(
      padding: const EdgeInsets.symmetric(vertical: AppDimens.xl),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                widget.value.toStringAsFixed(1),
                style: AppTextStyles.display,
              ),
              const SizedBox(width: AppDimens.xs),
              Text('kg', style: AppTextStyles.title),
            ],
          ),
          const SizedBox(height: AppDimens.lg),
          SizedBox(
            height: 72,
            child: Stack(
              children: [
                // La roulette est tournée d'un quart de tour : elle défile à
                // l'horizontale et ses traits deviennent des graduations.
                RotatedBox(
                  quarterTurns: 3,
                  child: ListWheelScrollView.useDelegate(
                    controller: _controller,
                    itemExtent: 12,
                    diameterRatio: 1000,
                    physics: const FixedExtentScrollPhysics(),
                    onSelectedItemChanged: (i) {
                      HapticFeedback.selectionClick();
                      widget.onChanged(WeightRuler.min + i * WeightRuler._step);
                    },
                    childDelegate: ListWheelChildBuilderDelegate(
                      childCount: count,
                      builder: (_, i) => Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          height: 2,
                          width: i % 10 == 0 ? 44 : (i % 2 == 0 ? 28 : 16),
                          color: AppColors.borderRaised,
                        ),
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: 3,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppColors.navy,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
