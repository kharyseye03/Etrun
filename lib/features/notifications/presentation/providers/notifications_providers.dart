import 'package:flutter/material.dart' show IconData, Icons;
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef AppNotification = ({
  String id,
  IconData icon,
  String title,
  String body,
  DateTime at,
});

/// shortcut: notifications d'exemple, à remplacer par l'API (ou les push)
/// au branchement.
final notificationsProvider = Provider<List<AppNotification>>((_) {
  final now = DateTime.now();
  return [
    (
      id: 'class-reminder',
      icon: Icons.event_available_rounded,
      title: 'Ton cours approche',
      body: 'HIIT Burn commence à 18:30 au Studio 1. Pense à ta serviette !',
      at: now.subtract(const Duration(minutes: 40)),
    ),
    (
      id: 'gym-hours',
      icon: Icons.schedule_rounded,
      title: 'Horaires des fêtes',
      body: 'FitClub ferme à 18 h le 24 et le 31 décembre.',
      at: now.subtract(const Duration(hours: 5)),
    ),
    (
      id: 'new-class',
      icon: Icons.fitness_center_rounded,
      title: 'Nouveau cours : Full Body',
      body: 'Coach Moussa lance un Full Body tous les soirs à 20:30.',
      at: now.subtract(const Duration(days: 1, hours: 2)),
    ),
    (
      id: 'welcome',
      icon: Icons.waving_hand_rounded,
      title: 'Bienvenue sur Etrun',
      body: 'Ta carte d\'accès est dans le rond QR, en bas de l\'écran.',
      at: now.subtract(const Duration(days: 4)),
    ),
  ];
});

/// Ids des notifications déjà lues.
final readNotificationsProvider = StateProvider<Set<String>>(
  (_) => const {'welcome'},
);

final unreadCountProvider = Provider<int>((ref) {
  final read = ref.watch(readNotificationsProvider);
  return ref
      .watch(notificationsProvider)
      .where((n) => !read.contains(n.id))
      .length;
});
