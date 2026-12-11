import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../gyms/presentation/providers/gyms_providers.dart';
import '../../data/models/plan.dart';

/// Salles de l'enseigne ouverte, pour choisir sa salle principale.
/// shortcut: noms de démo tirés de quartiers de Dakar, à remplacer par
/// la liste des salles renvoyée par l'API.
final clubsProvider = Provider<List<String>>((ref) {
  final gym = ref.watch(selectedGymProvider);
  if (gym == null) return const [];
  const areas = ['Plateau', 'Almadies', 'Mermoz', 'Point E', 'Ouakam'];
  return [for (final a in areas.take(gym.clubCount)) '${gym.name} $a'];
});

/// Moyens de paiement proposés au Récapitulatif.
enum PaymentMethod {
  wave('Wave', 'Tu valides le paiement dans l\'app Wave.'),
  orangeMoney(
    'Orange Money',
    'Tu reçois une demande de validation sur ton téléphone.',
  ),
  card('Carte bancaire', 'Visa ou Mastercard, paiement sécurisé.');

  const PaymentMethod(this.label, this.hint);

  final String label;
  final String hint;
}

/// Formules de l'enseigne ouverte. Valeurs d'exemple : l'API ne les ouvre
/// pas encore aux clients (voir etrun.md, « Voir les offres et le prix »).
final plansProvider = Provider<List<Plan>>((ref) {
  final gym = ref.watch(selectedGymProvider);
  if (gym == null) return const [];
  final name = gym.name;
  return [
    Plan(
      id: 'day',
      name: 'Pass journée',
      durationLabel: '1 jour',
      months: 0,
      price: 5000,
      gymsLabel: '1 salle',
      perks: ['Accès à $name pour la journée', 'Cours collectifs inclus'],
    ),
    Plan(
      id: 'month',
      name: 'Mensuel',
      durationLabel: '1 mois',
      months: 1,
      price: 25000,
      gymsLabel: '1 salle',
      perks: [
        'Accès illimité à $name',
        'Cours collectifs inclus',
        'Entrée avec ton QR',
      ],
    ),
    Plan(
      id: 'quarter',
      name: 'Trimestriel',
      durationLabel: '3 mois',
      months: 3,
      price: 65000,
      gymsLabel: '1 salle',
      popular: true,
      perks: [
        'Accès illimité à $name',
        'Cours collectifs inclus',
        'Entrée avec ton QR',
        'Suivi de tes séances dans l\'app',
      ],
    ),
    Plan(
      id: 'year',
      name: 'Annuel Premium',
      durationLabel: '12 mois',
      months: 12,
      price: 220000,
      gymsLabel: gym.clubsLabel,
      allClubs: true,
      perks: [
        'Accès à toutes les salles $name',
        'Cours collectifs inclus',
        'Entrée avec ton QR',
        'Suivi de tes séances dans l\'app',
      ],
    ),
  ];
});

typedef Purchase = ({
  String plan,
  String gym,
  int amount,
  PaymentMethod method,
  DateTime date,
});

/// Achats du membre, le plus récent d'abord.
/// shortcut: en mémoire avec un achat de démo, à remplacer par l'API.
final purchasesProvider = StateProvider<List<Purchase>>(
  (_) => [
    (
      plan: 'Premium Illimité',
      gym: 'FitClub Plateau',
      amount: 65000,
      method: PaymentMethod.wave,
      date: DateTime.now().subtract(const Duration(days: 17)),
    ),
  ],
);
