/// Cours collectif du planning d'une salle.
class GymClass {
  const GymClass({
    required this.id,
    required this.name,
    required this.category,
    required this.studio,
    required this.coach,
    required this.startsAt,
    required this.durationMinutes,
    required this.capacity,
    required this.spotsLeft,
    required this.level,
    required this.description,
  });

  final String id;
  final String name;

  /// « Cardio », « Force », « Bien-être »…
  final String category;
  final String studio;
  final String coach;
  final DateTime startsAt;
  final int durationMinutes;
  final int capacity;
  final int spotsLeft;
  final String level;
  final String description;

  bool get isFull => spotsLeft <= 0;
  DateTime get endsAt => startsAt.add(Duration(minutes: durationMinutes));
}
