enum MembershipStatus { active, expiringSoon, expired, suspended }

/// Abonnement du membre dans l'enseigne sélectionnée.
class Membership {
  const Membership({
    required this.planName,
    required this.gymName,
    required this.startDate,
    required this.endDate,
    required this.status,
  });

  final String planName;
  final String gymName;
  final DateTime startDate;
  final DateTime endDate;
  final MembershipStatus status;

  int get totalDays => endDate.difference(startDate).inDays;

  /// Statut réel à cette date : expiré après la fin, « bientôt expiré »
  /// dans les 7 derniers jours. Une suspension reste une suspension.
  MembershipStatus statusAt(DateTime now) {
    if (status == MembershipStatus.suspended) return status;
    if (!endDate.isAfter(now)) return MembershipStatus.expired;
    if (daysLeft(now) <= 7) return MembershipStatus.expiringSoon;
    return MembershipStatus.active;
  }

  bool expiredAt(DateTime now) => statusAt(now) == MembershipStatus.expired;

  int daysLeft(DateTime now) =>
      endDate.difference(now).inDays.clamp(0, totalDays);
}
