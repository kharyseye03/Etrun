import 'package:flutter/material.dart' show DateUtils;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../gyms/presentation/providers/gyms_providers.dart';
import '../../data/models/gym_class.dart';

// Valeurs d'exemple : au branchement de l'API (GET /classes?…,
// POST /classes/bookings), seuls ces providers changent.

const _catalog = [
  (
    h: 7,
    m: 0,
    name: 'Morning Cardio',
    cat: 'Cardio',
    coach: 'Coach Awa',
    min: 45,
    cap: 20,
    lvl: 'Tous niveaux',
  ),
  (
    h: 9,
    m: 30,
    name: 'Pilates',
    cat: 'Bien-être',
    coach: 'Coach Fatou',
    min: 50,
    cap: 14,
    lvl: 'Débutant',
  ),
  (
    h: 12,
    m: 30,
    name: 'Lunch Express',
    cat: 'Cardio',
    coach: 'Coach Moussa',
    min: 30,
    cap: 16,
    lvl: 'Intermédiaire',
  ),
  (
    h: 18,
    m: 30,
    name: 'HIIT Burn',
    cat: 'Cardio',
    coach: 'Coach Ibrahima',
    min: 45,
    cap: 20,
    lvl: 'Avancé',
  ),
  (
    h: 19,
    m: 30,
    name: 'Yoga Flow',
    cat: 'Bien-être',
    coach: 'Coach Fatou',
    min: 60,
    cap: 18,
    lvl: 'Tous niveaux',
  ),
  (
    h: 20,
    m: 30,
    name: 'Full Body',
    cat: 'Force',
    coach: 'Coach Moussa',
    min: 50,
    cap: 15,
    lvl: 'Intermédiaire',
  ),
];

const _descriptions = {
  'Cardio':
      'Un cours rythmé pour faire monter le cardio et brûler des calories. Prévois une serviette et de l\'eau.',
  'Bien-être':
      'Mobilité, respiration et gainage en douceur. Tapis fournis par la salle.',
  'Force':
      'Renforcement de tout le corps avec haltères et poids du corps. Le coach adapte les charges à ton niveau.',
};

/// Cours d'une journée dans la salle ouverte, triés par heure.
final classesForDayProvider = Provider.family<List<GymClass>, DateTime>((
  ref,
  day,
) {
  if (ref.watch(selectedGymProvider) == null) return const [];
  final date = DateUtils.dateOnly(day);
  return [
    for (final (i, c) in _catalog.indexed)
      // Le dimanche, pas de cours avant 9 h.
      if (!(date.weekday == DateTime.sunday && c.h < 9))
        GymClass(
          id: '${date.toIso8601String()}-$i',
          name: c.name,
          category: c.cat,
          studio: 'Studio ${i % 3 + 1}',
          coach: c.coach,
          startsAt: date.add(Duration(hours: c.h, minutes: c.m)),
          durationMinutes: c.min,
          capacity: c.cap,
          // Varie selon le jour ; un cours complet par jour pour la démo.
          spotsLeft: (c.cap * 7 + date.day * 3 + i * 5) % (c.cap + 1),
          level: c.lvl,
          description: _descriptions[c.cat]!,
        ),
  ];
});

/// Réservations et listes d'attente du membre, par id de cours.
class BookingsState {
  const BookingsState({this.booked = const {}, this.waitlisted = const {}});

  final Set<String> booked;
  final Set<String> waitlisted;
}

class BookingsNotifier extends Notifier<BookingsState> {
  @override
  // shortcut: HIIT Burn du jour réservé pour la démo, à remplacer par
  // GET /classes/bookings au branchement de l'API.
  BookingsState build() => BookingsState(
    booked: {'${DateUtils.dateOnly(DateTime.now()).toIso8601String()}-3'},
  );

  void book(String id) => state = BookingsState(
    booked: {...state.booked, id},
    waitlisted: state.waitlisted.difference({id}),
  );

  void cancel(String id) => state = BookingsState(
    booked: state.booked.difference({id}),
    waitlisted: state.waitlisted,
  );

  void joinWaitlist(String id) => state = BookingsState(
    booked: state.booked,
    waitlisted: {...state.waitlisted, id},
  );

  void leaveWaitlist(String id) => state = BookingsState(
    booked: state.booked,
    waitlisted: state.waitlisted.difference({id}),
  );
}

final bookingsProvider = NotifierProvider<BookingsNotifier, BookingsState>(
  BookingsNotifier.new,
);

/// Cours réservés ou en liste d'attente sur les 7 prochains jours, par heure.
final myBookingsProvider = Provider<List<GymClass>>((ref) {
  final bookings = ref.watch(bookingsProvider);
  final today = DateUtils.dateOnly(DateTime.now());
  return [
    for (var d = 0; d < 7; d++)
      for (final c in ref.watch(
        classesForDayProvider(today.add(Duration(days: d))),
      ))
        if (bookings.booked.contains(c.id) ||
            bookings.waitlisted.contains(c.id))
          c,
  ];
});
