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
      brandColor: Color(0xFFC6FF3D),
    ),
    Gym(
      id: 'iron-temple',
      name: 'Iron Temple',
      tagline: 'Force athlétique et haltérophilie',
      cities: ['Dakar'],
      clubCount: 2,
      brandColor: Color(0xFFFF6B00),
    ),
    Gym(
      id: 'pulse-studio',
      name: 'Pulse Studio',
      tagline: 'HIIT, spinning et boxe',
      cities: ['Dakar', 'Saint-Louis'],
      clubCount: 3,
      brandColor: Color(0xFF38BDF8),
    ),
    Gym(
      id: 'teranga-fitness',
      name: 'Teranga Fitness',
      tagline: 'La salle de quartier, ouverte 7 j/7',
      cities: ['Dakar', 'Thiès', 'Mbour'],
      clubCount: 6,
      brandColor: Color(0xFFF2F0E8),
    ),
    Gym(
      id: 'zen-loft',
      name: 'Zen Loft',
      tagline: 'Yoga, pilates et mobilité',
      cities: ['Dakar'],
      clubCount: 1,
      brandColor: Color(0xFFA78BFA),
    ),
    Gym(
      id: 'ocean-box',
      name: 'Ocean Box',
      tagline: 'Cross-training face à la mer',
      cities: ['Saint-Louis', 'Mbour'],
      clubCount: 2,
      brandColor: Color(0xFF22C55E),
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
