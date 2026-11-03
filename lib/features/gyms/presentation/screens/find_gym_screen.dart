import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../data/models/gym.dart';
import '../providers/gyms_providers.dart';
import '../widgets/city_filter.dart';
import '../widgets/gym_tile.dart';
import '../widgets/join_gym_sheet.dart';

/// Annuaire des enseignes : recherche par nom ou ville, puis Rejoindre.
class FindGymScreen extends ConsumerStatefulWidget {
  const FindGymScreen({
    super.key,
    this.onboarding = false,
    this.mandatory = false,
  });

  /// Deuxième étape de l'inscription : indicateur d'étape.
  final bool onboarding;

  /// Le membre n'a aucune enseigne : pas de retour possible, seulement
  /// rejoindre ou se déconnecter. Toujours vrai pendant l'inscription.
  final bool mandatory;

  bool get _locked => onboarding || mandatory;

  @override
  ConsumerState<FindGymScreen> createState() => _FindGymScreenState();
}

class _FindGymScreenState extends ConsumerState<FindGymScreen> {
  String _query = '';
  String? _city;

  List<Gym> _filter(List<Gym> gyms) {
    final q = _query.trim().toLowerCase();
    return gyms.where((g) {
      final matchesCity = _city == null || g.cities.contains(_city);
      final matchesQuery =
          q.isEmpty ||
          g.name.toLowerCase().contains(q) ||
          g.cities.any((c) => c.toLowerCase().contains(q));
      return matchesCity && matchesQuery;
    }).toList();
  }

  Future<void> _join(Gym gym) async {
    final confirmed = await showJoinGymSheet(context, gym);
    if (!confirmed || !mounted) return;
    ref.read(myGymsProvider.notifier).join(gym.id);
    context.go(RoutePaths.home);
  }

  @override
  Widget build(BuildContext context) {
    final directory = ref.watch(gymDirectoryProvider);
    final joined = ref.watch(myGymsProvider).joinedIds;
    final cities = {for (final g in directory) ...g.cities}.toList()..sort();
    final results = _filter(directory);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.xl,
                AppDimens.lg,
                AppDimens.xl,
                0,
              ),
              child:
                  Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (widget.onboarding) ...[
                            const StepIndicator(
                              current: 2,
                              total: 2,
                              label: 'Ta salle',
                            ),
                            const SizedBox(height: AppDimens.xl),
                          ] else if (!widget._locked) ...[
                            const EtBackButton(),
                            const SizedBox(height: AppDimens.xl),
                          ],
                          Text(
                            'Trouver ma salle',
                            style: AppTextStyles.headline,
                          ),
                          const SizedBox(height: AppDimens.sm),
                          Text(
                            'Rejoins l\'enseigne où tu t\'entraînes. Tu pourras en ajouter d\'autres plus tard.',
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
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  AppDimens.radiusPill,
                                ),
                                borderSide: const BorderSide(
                                  color: AppColors.border,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  AppDimens.radiusPill,
                                ),
                                borderSide: const BorderSide(
                                  color: AppColors.border,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  AppDimens.radiusPill,
                                ),
                                borderSide: const BorderSide(
                                  color: AppColors.primaryText,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.08, curve: Curves.easeOutCubic),
            ),
            const SizedBox(height: AppDimens.lg),
            CityFilter(
              cities: cities,
              selected: _city,
              onSelected: (c) => setState(() => _city = c),
            ).animate().fadeIn(delay: 150.ms, duration: 400.ms),
            const SizedBox(height: AppDimens.lg),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimens.xl),
              child: Text(
                results.length > 1
                    ? '${results.length} enseignes'
                    : '${results.length} enseigne',
                style: AppTextStyles.badge.copyWith(color: AppColors.textHint),
              ),
            ),
            const SizedBox(height: AppDimens.sm),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppDimens.screenPadding,
                  0,
                  AppDimens.screenPadding,
                  AppDimens.xxl,
                ),
                children: [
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
                            onTap: joined.contains(gym.id)
                                ? null
                                : () => _join(gym),
                          )
                          .animate()
                          .fadeIn(delay: (60 * i).ms, duration: 350.ms)
                          .slideY(begin: 0.15, curve: Curves.easeOutCubic),
                    ],
                  // Sans enseigne, pas d'accès à l'app : on explique
                  // pourquoi et on laisse une sortie.
                  if (widget._locked)
                    _NotListedFooter(
                      onLogout: () => context.go(RoutePaths.welcome),
                    ).animate().fadeIn(delay: 500.ms, duration: 400.ms),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// « Ta salle n'est pas encore sur Etrun ? » + Se déconnecter.
class _NotListedFooter extends StatelessWidget {
  const _NotListedFooter({required this.onLogout});

  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppDimens.xxl),
      child: Column(
        children: [
          const Divider(),
          const SizedBox(height: AppDimens.xl),
          Text(
            'Ta salle n\'est pas encore sur Etrun ?',
            style: AppTextStyles.body,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimens.xs),
          Text(
            'Parles-en à l\'accueil de ta salle. Tu pourras revenir dès '
            'qu\'elle sera disponible.',
            style: AppTextStyles.caption,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimens.md),
          EtButton.ghost(
            label: 'Se déconnecter',
            icon: Icons.logout_rounded,
            onPressed: onLogout,
          ),
        ],
      ),
    );
  }
}
