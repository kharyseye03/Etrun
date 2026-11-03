import 'package:flutter/material.dart';

import '../../core/constants/constants.dart';

/// « ÉTAPE 1/2 · TON COMPTE » + une jauge en segments.
class StepIndicator extends StatelessWidget {
  const StepIndicator({
    super.key,
    required this.current,
    required this.total,
    required this.label,
  });

  /// Étape en cours, à partir de 1.
  final int current;
  final int total;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'ÉTAPE $current/$total',
                style: TextStyle(color: AppColors.primaryText),
              ),
              TextSpan(text: '  ·  ${label.toUpperCase()}'),
            ],
          ),
          style: AppTextStyles.badge.copyWith(color: AppColors.textHint),
        ),
        const SizedBox(height: AppDimens.sm),
        Row(
          children: [
            for (var i = 1; i <= total; i++) ...[
              if (i > 1) const SizedBox(width: AppDimens.xs + 2),
              Expanded(
                child: _Segment(filled: i <= current, animate: i == current),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.filled, required this.animate});

  final bool filled;

  /// Le segment de l'étape en cours se remplit à l'apparition.
  final bool animate;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: Stack(
        children: [
          Container(height: 3, color: AppColors.border),
          if (filled)
            TweenAnimationBuilder<double>(
              tween: Tween(begin: animate ? 0 : 1, end: 1),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (_, v, _) => FractionallySizedBox(
                widthFactor: v,
                child: Container(height: 3, color: AppColors.primaryText),
              ),
            ),
        ],
      ),
    );
  }
}
