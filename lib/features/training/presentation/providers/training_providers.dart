import 'package:flutter_riverpod/flutter_riverpod.dart';

const trainingGoals = [
  (
    title: 'Perdre du poids',
    subtitle: 'Brûler du gras en gardant ton énergie.',
  ),
  (
    title: 'Prendre du muscle',
    subtitle: 'Gagner en volume, séance après séance.',
  ),
  (
    title: 'Gagner en force',
    subtitle: 'Soulever plus lourd sur les gros mouvements.',
  ),
  (
    title: 'Être en forme',
    subtitle: 'Un mélange de cardio, force et mobilité.',
  ),
];

/// Ce que le membre a répondu au questionnaire (mensurations, objectif, rythme).
class MemberProfile {
  const MemberProfile({
    required this.sex,
    required this.birthYear,
    required this.height,
    required this.weight,
    required this.targetWeight,
    required this.goal,
    required this.days,
  });

  final int? sex;
  final int birthYear;

  /// En cm.
  final int height;

  /// En kg.
  final double weight;

  /// En kg.
  final double targetWeight;

  /// Index dans [trainingGoals].
  final int goal;

  /// 0 = lundi.
  final List<int> days;

  double get bmi => weight / ((height / 100) * (height / 100));
}

/// shortcut: gardé en mémoire, perdu au redémarrage — à brancher sur
/// /fitness-tracker/members/… avec l'API.
final memberProfileProvider = StateProvider<MemberProfile?>((_) => null);

typedef Workout = ({String name, String focus, int minutes, int exercises});

/// shortcut: programmes d'exemple par objectif, en attendant l'API.
const _programs = <List<Workout>>[
  [
    (
      name: 'Cardio brûle-graisse',
      focus: 'Vélo · rameur · circuits',
      minutes: 40,
      exercises: 6,
    ),
    (
      name: 'Full body léger',
      focus: 'Tout le corps',
      minutes: 45,
      exercises: 7,
    ),
    (
      name: 'HIIT express',
      focus: 'Intervalles courts',
      minutes: 25,
      exercises: 5,
    ),
  ],
  [
    (
      name: 'Haut du corps',
      focus: 'Pecs · dos · épaules',
      minutes: 55,
      exercises: 7,
    ),
    (
      name: 'Bas du corps',
      focus: 'Quadriceps · fessiers',
      minutes: 50,
      exercises: 6,
    ),
    (
      name: 'Bras & gainage',
      focus: 'Biceps · triceps · abdos',
      minutes: 40,
      exercises: 6,
    ),
  ],
  [
    (name: 'Squat lourd', focus: 'Squat · fentes', minutes: 60, exercises: 5),
    (
      name: 'Développé couché',
      focus: 'Pecs · triceps',
      minutes: 55,
      exercises: 5,
    ),
    (
      name: 'Soulevé de terre',
      focus: 'Dos · ischios',
      minutes: 60,
      exercises: 4,
    ),
  ],
  [
    (name: 'Full body', focus: 'Tout le corps', minutes: 45, exercises: 7),
    (
      name: 'Cardio & mobilité',
      focus: 'Tapis · étirements',
      minutes: 35,
      exercises: 5,
    ),
    (
      name: 'Circuit training',
      focus: 'Enchaînements',
      minutes: 40,
      exercises: 6,
    ),
  ],
];

/// Une séance par jour choisi, en tournant dans le programme de l'objectif.
List<({int day, Workout workout})> weekPlan(MemberProfile p) {
  final program = _programs[p.goal];
  final days = [...p.days]..sort();
  return [
    for (final (i, d) in days.indexed)
      (day: d, workout: program[i % program.length]),
  ];
}
