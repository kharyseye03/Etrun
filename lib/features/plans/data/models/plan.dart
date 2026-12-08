/// Formule vendue par une enseigne (« Les offres » dans etrun.md).
class Plan {
  const Plan({
    required this.id,
    required this.name,
    required this.durationLabel,
    required this.months,
    required this.price,
    required this.gymsLabel,
    required this.perks,
    this.popular = false,
    this.allClubs = false,
  });

  /// Donne accès à toutes les salles de l'enseigne : pas de salle
  /// principale à choisir.
  final bool allClubs;

  /// Fin de l'abonnement s'il commence le jour [start].
  DateTime endFrom(DateTime start) => months == 0
      ? start
      : DateTime(start.year, start.month + months, start.day - 1);

  final String id;
  final String name;

  /// « 1 jour », « 3 mois »…
  final String durationLabel;

  /// Durée en mois, 0 pour un pass de moins d'un mois.
  final int months;

  /// Prix en francs CFA.
  final int price;

  /// Salles incluses : « 1 salle », « 4 salles ».
  final String gymsLabel;
  final List<String> perks;

  /// Mise en avant « Le plus choisi ».
  final bool popular;
}
