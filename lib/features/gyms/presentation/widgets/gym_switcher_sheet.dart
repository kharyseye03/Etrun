import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/widgets.dart';
import '../providers/gyms_providers.dart';
import 'gym_choice_tile.dart';

/// Changer d'enseigne depuis l'en-tête de l'Accueil.
Future<void> showGymSwitcherSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    // Au-dessus de la barre du bas, pas dessous.
    useRootNavigator: true,
    builder: (_) => const _GymSwitcherSheet(),
  );
}

class _GymSwitcherSheet extends ConsumerWidget {
  const _GymSwitcherSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gyms = ref.watch(joinedGymsProvider);
    final state = ref.watch(myGymsProvider);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppDimens.xl,
          AppDimens.md,
          AppDimens.xl,
          AppDimens.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderRaised,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppDimens.xl),
            Text('Changer d\'enseigne', style: AppTextStyles.title),
            const SizedBox(height: AppDimens.lg),
            for (final (i, gym) in gyms.indexed) ...[
              if (i > 0) const SizedBox(height: AppDimens.md),
              GymChoiceTile(
                gym: gym,
                selected: gym.id == state.selectedId,
                subscribed: state.subscribedIds.contains(gym.id),
                onTap: () async {
                  if (gym.id == state.selectedId) {
                    Navigator.of(context).pop();
                    return;
                  }
                  HapticFeedback.mediumImpact();
                  ref.read(myGymsProvider.notifier).select(gym.id);
                  await Future<void>.delayed(const Duration(milliseconds: 280));
                  if (context.mounted) Navigator.of(context).pop();
                },
              ),
            ],
            const SizedBox(height: AppDimens.md),
            Center(
              child: EtButton.ghost(
                label: 'Rejoindre une enseigne',
                icon: Icons.add_rounded,
                onPressed: () {
                  final router = GoRouter.of(context);
                  Navigator.of(context).pop();
                  router.push(RoutePaths.findGym);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
