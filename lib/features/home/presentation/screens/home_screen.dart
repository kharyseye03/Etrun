import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../gyms/presentation/providers/gyms_providers.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../gyms/presentation/widgets/gym_switcher_sheet.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';
import '../providers/home_providers.dart';
import '../widgets/gym_live_card.dart';
import '../widgets/home_header.dart';
import '../widgets/membership_card.dart';
import '../widgets/next_class_card.dart';
import '../widgets/today_timeline.dart';
import '../widgets/week_card.dart';
import '../widgets/welcome_gym_card.dart';

/// Accueil : abonnement, prochain cours, salle en direct et semaine.
/// La carte d'accès n'est pas ici : elle s'ouvre avec le rond QR de la
/// barre du bas, depuis n'importe quel onglet.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gym = ref.watch(selectedGymProvider);
    final membership = ref.watch(membershipProvider);
    final upcoming = ref.watch(upcomingClassProvider);
    final pulse = ref.watch(gymPulseProvider);
    final week = ref.watch(weekProvider);
    final classes = ref.watch(todayClassesProvider);
    void findGym() => context.push(RoutePaths.findGym);

    const gap = SizedBox(height: AppDimens.lg);

    final sections = <Widget>[
      HomeHeader(
        firstName: ref.watch(memberFirstNameProvider),
        lastName: ref.watch(memberLastNameProvider),
        gymName: gym?.name,
        onGymTap: gym == null ? findGym : () => showGymSwitcherSheet(context),
        onAvatarTap: () => context.go(RoutePaths.account),
        onBellTap: () => context.push(RoutePaths.notifications),
        unread: ref.watch(unreadCountProvider),
      ),
      const SizedBox(height: AppDimens.xl),
      if (gym == null)
        NoGymCard(onFind: findGym)
      else if (membership == null) ...[
        // Nouveau membre : on donne envie plutôt que de dire « rien ici ».
        WelcomeGymCard(gym: gym, onPlans: () => context.push(RoutePaths.plans)),
        if (classes.isNotEmpty) ...[
          const SizedBox(height: AppDimens.xl),
          _SectionTitle(
            'Aujourd\'hui à la salle',
            action: 'Planning',
            onAction: () => context.go(RoutePaths.planning),
          ),
          TodayTimeline(classes: classes),
        ],
      ] else
        MembershipCard(
          membership: membership,
          onRenew: () => context.push(RoutePaths.plans),
        ),
      if (upcoming != null) ...[gap, NextClassCard(upcoming: upcoming)],
      if (gym != null) ...[
        const SizedBox(height: AppDimens.xl),
        const _SectionTitle('La salle en ce moment'),
        GymLiveCard(
          opensAt: pulse.opensAt,
          closesAt: pulse.closesAt,
          hourly: pulse.hourly,
        ),
      ],
      // Un nouveau membre n'a pas encore de séances à afficher.
      if (membership != null) ...[
        gap,
        WeekCard(done: week.done, goal: week.goal),
      ],
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          // Marge basse : la barre du bas et son rond QR passent par-dessus.
          padding: const EdgeInsets.fromLTRB(
            AppDimens.screenPadding,
            AppDimens.lg,
            AppDimens.screenPadding,
            130,
          ),
          children: sections
              .animate(interval: 70.ms)
              .fadeIn(duration: 450.ms)
              .slideY(begin: 0.12, curve: Curves.easeOutCubic),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {this.action, this.onAction});

  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.cardTitle.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (action != null)
            Pressable(
              onTap: onAction ?? () {},
              child: Semantics(
                button: true,
                // Soulignement lime épais : le lime reste un fond, jamais
                // une couleur de texte sur blanc.
                child: Container(
                  padding: const EdgeInsets.only(bottom: 1),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: AppColors.accent, width: 3),
                    ),
                  ),
                  child: Text(
                    action!,
                    style: AppTextStyles.caption.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
