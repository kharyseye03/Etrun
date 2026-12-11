import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/constants.dart';
import '../../features/access_card/presentation/widgets/access_card_sheet.dart';

/// Squelette des écrans connectés : contenu + barre flottante navy.
///
/// Chaque onglet garde sa propre pile de navigation (StatefulShellRoute),
/// on retrouve donc l'écran où on l'avait laissé en revenant dessus.
/// Le rond QR surélevé n'est pas un onglet : il ouvre la carte d'accès
/// par-dessus l'onglet courant.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static const _tabs = [
    (icon: Icons.home_outlined, active: Icons.home_rounded, label: 'Accueil'),
    (
      icon: Icons.calendar_month_outlined,
      active: Icons.calendar_month_rounded,
      label: 'Planning',
    ),
    (
      icon: Icons.fitness_center_outlined,
      active: Icons.fitness_center_rounded,
      label: 'Entraînement',
    ),
    (
      icon: Icons.person_outline_rounded,
      active: Icons.person_rounded,
      label: 'Compte',
    ),
  ];

  static const _barHeight = 58.0;

  /// Hauteur dont le rond QR dépasse au-dessus de la barre.
  static const _raise = 26.0;

  void _go(int index) {
    if (index == shell.currentIndex) return;
    HapticFeedback.selectionClick();
    shell.goBranch(index);
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.paddingOf(context).bottom;
    // Décollée du bas : au-dessus de la barre système s'il y en a une.
    final lift = inset > 0 ? inset : 16.0;

    Widget tab(int i) => Expanded(
      child: _NavTab(
        icon: _tabs[i].icon,
        activeIcon: _tabs[i].active,
        label: _tabs[i].label,
        selected: shell.currentIndex == i,
        onTap: () => _go(i),
      ),
    );

    return Scaffold(
      // Le contenu défile sous la barre et se voit autour d'elle.
      extendBody: true,
      body: shell,
      // La zone au-dessus de la barre est vide sauf le rond : les touches
      // à côté passent au contenu.
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, lift),
        child: SizedBox(
          height: _raise + _barHeight,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: _barHeight,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: AppColors.navy,
                    borderRadius: BorderRadius.circular(_barHeight / 2),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.navy.withValues(alpha: 0.28),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      tab(0),
                      tab(1),
                      const Expanded(child: SizedBox()),
                      tab(2),
                      tab(3),
                    ],
                  ),
                ),
              ),
              Align(
                alignment: Alignment.topCenter,
                child: _QrButton(
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    showAccessCardSheet(context);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Icône active en blanc : le point lime suffit à la signaler.
    final color = selected
        ? AppColors.cloud
        : AppColors.cloud.withValues(alpha: 0.5);

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (child, anim) =>
                  ScaleTransition(scale: anim, child: child),
              child: Icon(
                selected ? activeIcon : icon,
                key: ValueKey(selected),
                color: color,
                size: 25,
              ),
            ),
            const SizedBox(height: 5),
            // Témoin d'onglet actif : un petit point lime.
            AnimatedScale(
              scale: selected ? 1 : 0,
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutBack,
              child: Container(
                width: 5,
                height: 5,
                decoration: const BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Rond navy surélevé, liseré blanc, icône lime : ouvre la carte d'accès.
class _QrButton extends StatelessWidget {
  const _QrButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Afficher ma carte d\'accès',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            color: AppColors.navy,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.surface, width: 5),
            boxShadow: [
              BoxShadow(
                color: AppColors.navy.withValues(alpha: 0.22),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(
            Icons.qr_code_scanner_rounded,
            size: 28,
            color: AppColors.accent,
          ),
        ),
      ),
    );
  }
}
