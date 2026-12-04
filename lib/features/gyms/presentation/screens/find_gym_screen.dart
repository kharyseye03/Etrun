import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../data/models/gym.dart';
import '../providers/gyms_providers.dart';
import '../widgets/gym_filter_bar.dart';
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

  /// Ville filtrée, ou `null` pour « Toutes ».
  String? _city;

  /// Villes de l'annuaire, sans doublon, pour les pastilles de filtre.
  List<String> _cities(List<Gym> gyms) {
    final set = <String>{for (final g in gyms) ...g.cities};
    return set.toList()..sort();
  }

  List<Gym> _filter(List<Gym> gyms) {
    final q = _query.trim().toLowerCase();
    return gyms.where((g) {
      final matchesQuery =
          q.isEmpty ||
          g.name.toLowerCase().contains(q) ||
          g.cities.any((c) => c.toLowerCase().contains(q));
      final matchesCity = _city == null || g.cities.contains(_city);
      return matchesQuery && matchesCity;
    }).toList();
  }

  Future<void> _join(Gym gym) async {
    final confirmed = await showJoinGymSheet(context, gym);
    if (!confirmed || !mounted) return;
    ref.read(myGymsProvider.notifier).join(gym.id);
    _continue();
  }

  /// Pendant l'inscription : un court loading, puis l'Accueil. Sinon (ajout
  /// d'une enseigne depuis l'app), retour direct à l'Accueil.
  ///
  /// Le questionnaire de profil (mensurations) est repoussé après le Home —
  /// on garde l'écran en code mais on ne l'enchaîne plus ici pour le moment.
  // void _continue() =>
  //     context.go(widget.onboarding ? RoutePaths.profileSetup : RoutePaths.home);
  void _continue() =>
      context.go(widget.onboarding ? RoutePaths.preparing : RoutePaths.home);

  @override
  Widget build(BuildContext context) {
    final joined = ref.watch(myGymsProvider).joinedIds;
    final directory = ref.watch(gymDirectoryProvider);
    final results = _filter(directory);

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
            const _Title(),
            const SizedBox(height: AppDimens.md),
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
            const SizedBox(height: AppDimens.lg),
            GymFilterBar(
              cities: _cities(directory),
              selected: _city,
              onSelected: (city) => setState(() => _city = city),
            ),
            const SizedBox(height: AppDimens.xl),
            if (results.isEmpty)
              const EmptyState(
                icon: Icons.search_off_rounded,
                title: 'Aucune salle trouvée',
                message: 'Essaie un autre nom ou une autre ville.',
              )
            else ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  results.length > 1
                      ? '${results.length} enseignes autour de toi'
                      : '1 enseigne autour de toi',
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: AppDimens.md + 2),
              for (final (i, gym) in results.indexed) ...[
                if (i > 0) const SizedBox(height: AppDimens.md + 2),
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

/// Titre éditorial sur deux lignes, avec un trait lime sous « salle ».
///
/// Le lime n'est jamais du texte sur fond clair : ici c'est un aplat
/// (le trait), posé sous le mot, conforme à la charte.
class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Trouver ma', style: AppTextStyles.headline),
        const SizedBox(height: 2),
        IntrinsicWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'salle',
                style: AppTextStyles.headline.copyWith(fontSize: 38),
              ),
              const SizedBox(height: 4),
              SizedBox(
                height: 12,
                child: CustomPaint(painter: _SwooshPainter()),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Trait lime tracé à la main sous « salle » : une courbe qui remonte vers
/// la droite, bouts arrondis. Dessiné plutôt que posé en aplat pour éviter
/// l'effet « surligneur » trop rigide.
class _SwooshPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.accent
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(0, size.height * 0.35)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height,
        size.width,
        size.height * 0.1,
      );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SwooshPainter oldDelegate) => false;
}
