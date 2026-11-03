import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/constants.dart';

/// Pastilles de filtre par ville, défilables horizontalement.
class CityFilter extends StatelessWidget {
  const CityFilter({
    super.key,
    required this.cities,
    required this.selected,
    required this.onSelected,
  });

  final List<String> cities;

  /// `null` = toutes les villes.
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final options = <String?>[null, ...cities];

    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.screenPadding,
        ),
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppDimens.sm),
        itemBuilder: (_, i) {
          final city = options[i];
          final active = city == selected;
          return GestureDetector(
            onTap: () {
              if (active) return;
              HapticFeedback.selectionClick();
              onSelected(city);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: AppDimens.lg),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                border: Border.all(
                  color: active ? AppColors.primary : AppColors.border,
                ),
              ),
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 220),
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w600,
                  color: active ? AppColors.onPrimary : AppColors.textSecondary,
                ),
                child: Text(city ?? 'Toutes'),
              ),
            ),
          );
        },
      ),
    );
  }
}
