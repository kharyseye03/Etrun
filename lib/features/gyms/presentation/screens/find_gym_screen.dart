import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../data/models/gym.dart';
import '../providers/gyms_providers.dart';
import '../widgets/gym_tile.dart';
import '../widgets/join_gym_sheet.dart';

/// Annuaire des enseignes : recherche par nom ou ville, puis Rejoindre.
class FindGymScreen extends ConsumerStatefulWidget {
  const FindGymScreen({super.key, this.onboarding = false});

  /// Juste après l'inscription : pas de retour vers le formulaire, un
  /// « Plus tard », puis le questionnaire de profil.
  final bool onboarding;

  @override
  ConsumerState<FindGymScreen> createState() => _FindGymScreenState();
}

class _FindGymScreenState extends ConsumerState<FindGymScreen> {
  String _query = '';

  List<Gym> _filter(List<Gym> gyms) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return gyms;
    return gyms
        .where(
          (g) =>
              g.name.toLowerCase().contains(q) ||
              g.cities.any((c) => c.toLowerCase().contains(q)),
        )
        .toList();
  }

  Future<void> _join(Gym gym) async {
    final confirmed = await showJoinGymSheet(context, gym);
    if (!confirmed || !mounted) return;
    ref.read(myGymsProvider.notifier).join(gym.id);
    _continue();
  }

  /// Pendant l'inscription, on enchaîne sur le profil ; sinon, l'Accueil.
  void _continue() =>
      context.go(widget.onboarding ? RoutePaths.profileSetup : RoutePaths.home);

  @override
  Widget build(BuildContext context) {
    final joined = ref.watch(myGymsProvider).joinedIds;
    final results = _filter(ref.watch(gymDirectoryProvider));

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppDimens.screenPadding,
            AppDimens.lg,
            AppDimens.screenPadding,
            AppDimens.xxl,
          ),
          children: [
            if (widget.onboarding)
              Align(
                alignment: Alignment.centerRight,
                child: Pressable(
                  onTap: _continue,
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimens.sm),
                    child: Text(
                      'Plus tard',
                      style: AppTextStyles.button.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              )
            else
              const Align(
                alignment: Alignment.centerLeft,
                child: EtBackButton(),
              ),
            const SizedBox(height: AppDimens.lg),
            Text('Trouver ma salle', style: AppTextStyles.headline),
            const SizedBox(height: AppDimens.sm),
            Text(
              'Rejoins l\'enseigne où tu t\'entraînes. Tu pourras en ajouter '
              'd\'autres plus tard.',
              style: AppTextStyles.caption.copyWith(fontSize: 15),
            ),
            const SizedBox(height: AppDimens.xl),
            TextField(
              onChanged: (v) => setState(() => _query = v),
              style: AppTextStyles.body,
              cursorColor: AppColors.primaryText,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Nom de la salle ou ville',
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppColors.textHint,
                  size: 22,
                ),
                border: _pill(AppColors.border),
                enabledBorder: _pill(AppColors.border),
                focusedBorder: _pill(AppColors.primaryText, width: 1.5),
              ),
            ),
            const SizedBox(height: AppDimens.xl),
            if (results.isEmpty)
              const EmptyState(
                icon: Icons.search_off_rounded,
                title: 'Aucune salle trouvée',
                message: 'Essaie un autre nom ou une autre ville.',
              )
            else
              for (final (i, gym) in results.indexed) ...[
                if (i > 0) const SizedBox(height: AppDimens.md),
                GymTile(
                      key: ValueKey(gym.id),
                      gym: gym,
                      joined: joined.contains(gym.id),
                      onTap: joined.contains(gym.id) ? null : () => _join(gym),
                    )
                    .animate()
                    .fadeIn(delay: (70 * i).ms, duration: 350.ms)
                    .slideY(begin: 0.15, curve: Curves.easeOutCubic),
              ],
          ],
        ),
      ),
    );
  }

  OutlineInputBorder _pill(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusPill),
        borderSide: BorderSide(color: color, width: width),
      );
}
