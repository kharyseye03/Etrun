import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/widgets.dart';
import '../providers/gyms_providers.dart';
import '../widgets/gym_choice_tile.dart';

/// Après connexion, quand le membre a plusieurs enseignes : il choisit
/// celle à ouvrir.
class MyGymsScreen extends ConsumerWidget {
  const MyGymsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gyms = ref.watch(joinedGymsProvider);
    final state = ref.watch(myGymsProvider);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppDimens.xl),
          children: [
            Text('Mes enseignes', style: AppTextStyles.headline),
            const SizedBox(height: AppDimens.sm),
            Text(
              'Où t\'entraînes-tu aujourd\'hui ?',
              style: AppTextStyles.caption.copyWith(fontSize: 15),
            ),
            const SizedBox(height: AppDimens.xxl),
            for (final (i, gym) in gyms.indexed) ...[
              if (i > 0) const SizedBox(height: AppDimens.md),
              GymChoiceTile(
                    gym: gym,
                    selected: gym.id == state.selectedId,
                    subscribed: state.subscribedIds.contains(gym.id),
                    onTap: () async {
                      HapticFeedback.mediumImpact();
                      ref.read(myGymsProvider.notifier).select(gym.id);
                      // Laisse voir la coche avant de partir.
                      await Future<void>.delayed(
                        const Duration(milliseconds: 280),
                      );
                      if (context.mounted) context.go(RoutePaths.home);
                    },
                  )
                  .animate()
                  .fadeIn(delay: (80 * i).ms, duration: 350.ms)
                  .slideY(begin: 0.15, curve: Curves.easeOutCubic),
            ],
            const SizedBox(height: AppDimens.xl),
            Center(
              child: EtButton.ghost(
                label: 'Rejoindre une autre enseigne',
                icon: Icons.add_rounded,
                onPressed: () => context.push(RoutePaths.findGym),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
