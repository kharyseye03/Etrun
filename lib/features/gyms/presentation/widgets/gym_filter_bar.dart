import 'package:flutter/material.dart';

import '../../../../core/constants/constants.dart';
import '../../../../shared/widgets/widgets.dart';

/// Pastilles de filtrage de l'annuaire : « Toutes », puis une ville par salle.
///
/// Défile à l'horizontale. La pastille active passe en navy, texte lime, à
/// l'image du bouton QR et du bouton « rejoindre » : le lime reste une touche.
class GymFilterBar extends StatelessWidget {
  const GymFilterBar({
    super.key,
    required this.cities,
    required this.selected,
    required this.onSelected,
  });

  /// Villes disponibles. La pastille « Toutes » est ajoutée en tête.
  final List<String> cities;

  /// Ville filtrée, ou `null` pour « Toutes ».
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        children: [
          _Pill(
            label: 'Toutes',
            icon: Icons.fitness_center_rounded,
            selected: selected == null,
            onTap: () => onSelected(null),
          ),
          for (final city in cities) ...[
            const SizedBox(width: AppDimens.sm),
            _Pill(
              label: city,
              icon: Icons.place_rounded,
              selected: selected == city,
              onTap: () => onSelected(city),
            ),
          ],
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? AppColors.onPrimary : AppColors.textSecondary;

    return Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.lg),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusPill),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: fg),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTextStyles.button.copyWith(fontSize: 14, color: fg),
            ),
          ],
        ),
      ),
    );
  }
}
