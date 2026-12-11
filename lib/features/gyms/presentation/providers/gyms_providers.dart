import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/gym.dart';

// Valeurs d'exemple le temps de construire l'UI. L'annuaire public
// n'existe pas encore côté serveur (voir etrun.md).

final gymDirectoryProvider = Provider<List<Gym>>(
  (_) => const [
    Gym(
      id: 'fitclub',
      name: 'FitClub',
      tagline: 'Musculation, cardio et cours collectifs',
      cities: ['Dakar', 'Thiès'],
      clubCount: 4,
      brandColor: Color(0xFF102C40),
    ),
    Gym(
      id: 'iron-temple',
      name: 'Iron Temple',
      tagline: 'Force athlétique et haltérophilie',
      cities: ['Dakar'],
      clubCount: 2,
      brandColor: Color(0xFFC2410C),
    ),
    Gym(
      id: 'pulse-studio',
      name: 'Pulse Studio',
      tagline: 'HIIT, spinning et boxe',
      cities: ['Dakar', 'Saint-Louis'],
      clubCount: 3,
      brandColor: Color(0xFF0369A1),
    ),
    Gym(
      id: 'teranga-fitness',
      name: 'Teranga Fitness',
      tagline: 'La salle de quartier, ouverte 7 j/7',
      cities: ['Dakar', 'Thiès', 'Mbour'],
      clubCount: 6,
      brandColor: Color(0xFF3F3F46),
    ),
  ],
);

/// Enseignes rejointes par le membre, et celle qui est ouverte.
class MyGymsState {
  const MyGymsState({
    this.joinedIds = const [],
    this.subscribedIds = const {},
    this.selectedId,
  });

  final List<String> joinedIds;

  /// Enseignes où le membre a un abonnement actif.
  final Set<String> subscribedIds;
  final String? selectedId;
}

class MyGymsNotifier extends Notifier<MyGymsState> {
  // Compte de démo (connexion) : deux enseignes, abonné chez FitClub.
  @override
  MyGymsState build() => const MyGymsState(
    joinedIds: ['fitclub', 'pulse-studio'],
    subscribedIds: {'fitclub'},
    selectedId: 'fitclub',
  );

  /// Nouveau compte : aucune enseigne, aucun abonnement.
  void reset() => state = const MyGymsState();

  /// Ouvre une enseigne déjà rejointe.
  void select(String gymId) {
    state = MyGymsState(
      joinedIds: state.joinedIds,
      subscribedIds: state.subscribedIds,
      selectedId: gymId,
    );
  }

  /// Rejoint une enseigne et l'ouvre aussitôt.
  void join(String gymId) {
    state = MyGymsState(
      joinedIds: {...state.joinedIds, gymId}.toList(),
      subscribedIds: state.subscribedIds,
      selectedId: gymId,
    );
  }

  /// Quitte une enseigne ; si c'était celle ouverte, ouvre la suivante.
  void leave(String gymId) {
    final joined = state.joinedIds.where((id) => id != gymId).toList();
    state = MyGymsState(
      joinedIds: joined,
      subscribedIds: state.subscribedIds.difference({gymId}),
      selectedId: state.selectedId == gymId
          ? joined.firstOrNull
          : state.selectedId,
    );
  }

  /// Abonnement acheté dans une enseigne.
  void subscribe(String gymId) {
    state = MyGymsState(
      joinedIds: state.joinedIds,
      subscribedIds: {...state.subscribedIds, gymId},
      selectedId: state.selectedId,
    );
  }
}

final myGymsProvider = NotifierProvider<MyGymsNotifier, MyGymsState>(
  MyGymsNotifier.new,
);

/// Enseignes rejointes, dans l'ordre où le membre les a rejointes.
final joinedGymsProvider = Provider<List<Gym>>((ref) {
  final directory = ref.watch(gymDirectoryProvider);
  return [
    for (final id in ref.watch(myGymsProvider).joinedIds)
      directory.firstWhere((g) => g.id == id),
  ];
});

final selectedGymProvider = Provider<Gym?>((ref) {
  final id = ref.watch(myGymsProvider).selectedId;
  if (id == null) return null;
  return ref.watch(gymDirectoryProvider).firstWhere((g) => g.id == id);
});
