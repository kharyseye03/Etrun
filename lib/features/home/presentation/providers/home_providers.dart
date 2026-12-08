import 'package:flutter/material.dart' show DateUtils;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../gyms/presentation/providers/gyms_providers.dart';
import '../../data/models/membership.dart';
import '../../data/models/upcoming_class.dart';

// Valeurs d'exemple le temps de construire l'UI. Au branchement de
// l'API, seuls ces providers changent : les écrans n'y verront rien.

final memberFirstNameProvider = Provider<String>((_) => 'Awa');
final memberLastNameProvider = Provider<String>((_) => 'Diop');
final memberEmailProvider = Provider<String>((_) => 'awa.diop@exemple.sn');

/// Abonnements achetés dans l'app pendant la session, par enseigne.
/// shortcut: en mémoire seulement, à remplacer par l'API d'achat.
final purchasedMembershipsProvider = StateProvider<Map<String, Membership>>(
  (_) => const {},
);

/// Abonnement dans l'enseigne ouverte, `null` s'il n'y en a pas.
final membershipProvider = Provider<Membership?>((ref) {
  final gyms = ref.watch(myGymsProvider);
  if (!gyms.subscribedIds.contains(gyms.selectedId)) return null;
  final bought = ref.watch(purchasedMembershipsProvider)[gyms.selectedId];
  if (bought != null) return bought;
  final now = DateTime.now();
  return Membership(
    planName: 'Premium Illimité',
    gymName: 'FitClub Plateau',
    startDate: now.subtract(const Duration(days: 17)),
    endDate: now.add(const Duration(days: 73)),
    status: MembershipStatus.active,
  );
});

final upcomingClassProvider = Provider<UpcomingClass?>((ref) {
  if (ref.watch(membershipProvider) == null) return null;
  return UpcomingClass(
    name: 'HIIT Burn',
    studio: 'Studio 2',
    coach: 'Coach Ibrahima',
    startsAt: DateTime.now().add(const Duration(hours: 2, minutes: 45)),
    durationMinutes: 45,
  );
});

/// Activité du jour et objectifs. Tout à zéro tant que les données santé
/// du téléphone ne sont pas branchées.
final todayActivityProvider =
    Provider<
      ({
        int steps,
        int stepsGoal,
        int kcal,
        int kcalGoal,
        int minutes,
        int minutesGoal,
      })
    >(
      (_) => (
        steps: 0,
        stepsGoal: 8000,
        kcal: 0,
        kcalGoal: 500,
        minutes: 0,
        minutesGoal: 45,
      ),
    );

/// Cours de la journée dans la salle ouverte.
final todayClassesProvider = Provider<List<UpcomingClass>>((ref) {
  if (ref.watch(selectedGymProvider) == null) return const [];
  final today = DateUtils.dateOnly(DateTime.now());
  return [
    UpcomingClass(
      name: 'HIIT Burn',
      studio: 'Studio 2',
      coach: 'Coach Ibrahima',
      startsAt: today.add(const Duration(hours: 18, minutes: 30)),
      durationMinutes: 45,
      spotsLeft: 6,
    ),
    UpcomingClass(
      name: 'Yoga Flow',
      studio: 'Studio 1',
      coach: 'Coach Fatou',
      startsAt: today.add(const Duration(hours: 19, minutes: 30)),
      durationMinutes: 60,
      spotsLeft: 12,
    ),
    UpcomingClass(
      name: 'Full Body',
      studio: 'Studio 3',
      coach: 'Coach Moussa',
      startsAt: today.add(const Duration(hours: 20, minutes: 30)),
      durationMinutes: 50,
      spotsLeft: 3,
    ),
  ];
});

/// Horaires du jour et affluence heure par heure dans la salle ouverte.
final gymPulseProvider =
    Provider<({int opensAt, int closesAt, List<int> hourly})>(
      (_) => (
        opensAt: 6,
        closesAt: 22,
        // Affluence habituelle de 0 à 100, une valeur par heure de
        // l'ouverture (6 h) à la fermeture (22 h) comprises.
        hourly: const [
          15, 30, 55, 70, 50, 35, 30, 25, 30, 40, 55, 75, 90, 85, 60, 40, 20, //
        ],
      ),
    );

/// Semaine en cours, du lundi au dimanche : séance faite ou non, et
/// l'objectif hebdomadaire du membre.
final weekProvider = Provider<({List<bool> done, int goal})>(
  (_) => (done: [true, false, true, true, false, false, false], goal: 4),
);
