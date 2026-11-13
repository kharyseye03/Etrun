import 'dart:ui';

/// Enseigne : une marque de salles (ex. « FitClub »), avec plusieurs salles.
class Gym {
  const Gym({
    required this.id,
    required this.name,
    required this.tagline,
    required this.cities,
    required this.clubCount,
    required this.brandColor,
  });

  final String id;
  final String name;
  final String tagline;
  final List<String> cities;
  final int clubCount;

  /// Couleur du monogramme, en attendant les vrais logos.
  final Color brandColor;

  String get initials {
    final words = name.split(' ').where((w) => w.isNotEmpty).toList();
    if (words.length == 1) return words.first.substring(0, 2).toUpperCase();
    return (words[0][0] + words[1][0]).toUpperCase();
  }

  String get clubsLabel => clubCount > 1 ? '$clubCount salles' : '1 salle';

  /// Photo de l'enseigne. shortcut: image locale de démo, à remplacer par
  /// l'URL renvoyée par l'annuaire quand il existera côté serveur.
  String get image => 'assets/images/gyms/$id.jpg';
}
