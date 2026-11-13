import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../gyms/presentation/providers/gyms_providers.dart';
import '../../../gyms/presentation/widgets/gym_switcher_sheet.dart';
import '../providers/home_providers.dart';
import '../widgets/access_card_cta.dart';
import '../widgets/home_header.dart';
import '../widgets/membership_card.dart';
import '../widgets/month_stats.dart';
import '../widgets/next_class_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gym = ref.watch(selectedGymProvider);
    final membership = ref.watch(membershipProvider);
    final upcoming = ref.watch(upcomingClassProvider);
    final stats = ref.watch(monthStatsProvider);
    void findGym() => context.push(RoutePaths.findGym);

    final sections = <Widget>[
      HomeHeader(
        firstName: ref.watch(memberFirstNameProvider),
        gymName: membership?.gymName ?? gym?.name ?? 'Bienvenue',
        onGymTap: gym == null ? findGym : () => showGymSwitcherSheet(context),
      ),
      const SizedBox(height: AppDimens.xl),
      if (gym == null)
        NoGymCard(onFind: findGym)
      else if (membership == null)
        NoMembershipCard(onChoose: () {})
      else
        MembershipCard(membership: membership),
      const SizedBox(height: AppDimens.md),
      if (membership != null) ...[
        AccessCardCta(onTap: () => context.go(RoutePaths.accessCard)),
        const SizedBox(height: AppDimens.md),
      ],
      if (upcoming != null) ...[
        NextClassCard(upcoming: upcoming),
        const SizedBox(height: AppDimens.xl),
      ],
      // Un nouveau membre n'a pas encore de séances à afficher.
      if (membership != null) ...[
        Text('Ce mois-ci', style: AppTextStyles.title),
        const SizedBox(height: AppDimens.md),
        MonthStats(
          sessions: stats.sessions,
          streak: stats.streak,
          kcal: stats.kcal,
        ),
      ],
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          // Marge basse : la barre de navigation flotte par-dessus.
          padding: const EdgeInsets.fromLTRB(
            AppDimens.screenPadding,
            AppDimens.lg,
            AppDimens.screenPadding,
            120,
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
