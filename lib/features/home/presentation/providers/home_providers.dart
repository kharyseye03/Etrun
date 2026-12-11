import 'package:flutter/material.dart' show DateUtils;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../gyms/presentation/providers/gyms_providers.dart';
import '../../data/models/membership.dart';
import '../../../classes/data/models/gym_class.dart';
import '../../../classes/presentation/providers/classes_providers.dart';

// Valeurs d'exemple le temps de construire l'UI. Au branchement de
// l'API, seuls ces providers changent : les écrans n'y verront rien.

// Modifiables depuis « Mon profil ».
final memberFirstNameProvider = StateProvider<String>((_) => 'Awa');
final memberLastNameProvider = StateProvider<String>((_) => 'Diop');
final memberEmailProvider = StateProvider<String>((_) => 'awa.diop@exemple.sn');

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

/// Prochain cours réservé (pas la liste d'attente), s'il y en a un.
final upcomingClassProvider = Provider<GymClass?>((ref) {
  if (ref.watch(membershipProvider) == null) return null;
  final now = DateTime.now();
  final booked = ref.watch(bookingsProvider).booked;
  for (final c in ref.watch(myBookingsProvider)) {
    if (booked.contains(c.id) && c.startsAt.isAfter(now)) return c;
  }
  return null;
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

/// Les 3 prochains cours du jour dans la salle ouverte (en cours ou à venir).
final todayClassesProvider = Provider<List<GymClass>>((ref) {
  final now = DateTime.now();
  return ref
      .watch(classesForDayProvider(DateUtils.dateOnly(now)))
      .where((c) => c.endsAt.isAfter(now))
      .take(3)
      .toList();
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
