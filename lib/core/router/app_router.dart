import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/account/presentation/screens/account_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/classes/data/models/gym_class.dart';
import '../../features/classes/presentation/screens/class_detail_screen.dart';
import '../../features/classes/presentation/screens/planning_screen.dart';
import '../../features/gyms/presentation/screens/find_gym_screen.dart';
import '../../features/gyms/presentation/screens/my_gyms_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/plans/data/models/plan.dart';
import '../../features/plans/presentation/screens/plan_confirmed_screen.dart';
import '../../features/plans/presentation/screens/plan_recap_screen.dart';
import '../../features/plans/presentation/screens/plans_screen.dart';
import '../../features/profile_setup/presentation/screens/profile_setup_screen.dart';
import '../../features/starter/presentation/screens/onboarding_screen.dart';
import '../../features/starter/presentation/screens/preparing_screen.dart';
import '../../features/starter/presentation/screens/splash_screen.dart';
import '../../features/account/presentation/screens/change_password_screen.dart';
import '../../features/account/presentation/screens/edit_profile_screen.dart';
import '../../features/account/presentation/screens/purchases_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/training/presentation/providers/training_providers.dart';
import '../../features/training/presentation/screens/training_screen.dart';
import '../../features/training/presentation/screens/workout_session_screen.dart';
import '../../shared/layout/main_shell.dart';

/// Route path constants.
abstract final class RoutePaths {
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String register = '/register';
  static const String onboardingGym = '/register/gym';
  static const String profileSetup = '/training/setup';
  static const String preparing = '/preparing';
  static const String findGym = '/gyms/find';
  static const String myGyms = '/gyms';
  static const String forgotPassword = '/forgot-password';
  static const String splash = '/';
  static const String home = '/home';
  static const String planning = '/planning';
  static const String training = '/training';
  static const String account = '/account';
  static const String plans = '/plans';
  static const String planRecap = '/plans/recap';
  static const String planConfirmed = '/plans/confirmed';
  static const String classDetail = '/class';
  static const String workoutSession = '/workout';
  static const String notifications = '/notifications';
  static const String editProfile = '/account/profile';
  static const String changePassword = '/account/password';
  static const String purchases = '/account/purchases';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: RoutePaths.splash,
    //initialLocation: RoutePaths.home,
    routes: [
      GoRoute(path: RoutePaths.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: RoutePaths.welcome,
        pageBuilder: (_, state) => _fade(state, const OnboardingScreen()),
      ),
      GoRoute(path: RoutePaths.login, builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: RoutePaths.forgotPassword,
        builder: (_, _) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: RoutePaths.register,
        builder: (_, _) => const RegisterScreen(),
      ),
      GoRoute(
        path: RoutePaths.onboardingGym,
        builder: (_, _) => const FindGymScreen(onboarding: true),
      ),
      GoRoute(
        path: RoutePaths.myGyms,
        pageBuilder: (_, state) => _fade(state, const MyGymsScreen()),
      ),
      GoRoute(
        path: RoutePaths.findGym,
        builder: (_, _) => const FindGymScreen(),
      ),
      GoRoute(
        path: RoutePaths.profileSetup,
        pageBuilder: (_, state) => _fade(state, const ProfileSetupScreen()),
      ),
      GoRoute(
        path: RoutePaths.preparing,
        pageBuilder: (_, state) => _fade(state, const PreparingScreen()),
      ),
      GoRoute(path: RoutePaths.plans, builder: (_, _) => const PlansScreen()),
      GoRoute(
        path: RoutePaths.editProfile,
        builder: (_, _) => const EditProfileScreen(),
      ),
      GoRoute(
        path: RoutePaths.changePassword,
        builder: (_, _) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: RoutePaths.purchases,
        builder: (_, _) => const PurchasesScreen(),
      ),
      GoRoute(
        path: RoutePaths.notifications,
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(
        path: RoutePaths.workoutSession,
        builder: (_, state) =>
            WorkoutSessionScreen(workout: state.extra! as Workout),
      ),
      GoRoute(
        path: RoutePaths.classDetail,
        builder: (_, state) =>
            ClassDetailScreen(course: state.extra! as GymClass),
      ),
      GoRoute(
        path: RoutePaths.planRecap,
        builder: (_, state) => PlanRecapScreen(plan: state.extra! as Plan),
      ),
      GoRoute(
        path: RoutePaths.planConfirmed,
        pageBuilder: (_, state) => _fade(state, const PlanConfirmedScreen()),
      ),
      StatefulShellRoute.indexedStack(
        pageBuilder: (_, state, shell) => _fade(state, MainShell(shell: shell)),
        branches: [
          _branch(RoutePaths.home, const HomeScreen()),
          _branch(RoutePaths.planning, const PlanningScreen()),
          _branch(RoutePaths.training, const TrainingScreen()),
          _branch(RoutePaths.account, const AccountScreen()),
        ],
      ),
    ],
  );
});

StatefulShellBranch _branch(String path, Widget screen) {
  return StatefulShellBranch(
    routes: [GoRoute(path: path, builder: (_, _) => screen)],
  );
}

/// Fondu pour les changements d'univers (accueil ↔ espace connecté).
CustomTransitionPage<void> _fade(GoRouterState state, Widget child) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 500),
    transitionsBuilder: (_, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: child,
    ),
  );
}
