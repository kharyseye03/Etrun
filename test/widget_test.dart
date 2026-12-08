import 'package:e_trun/features/home/data/models/membership.dart';
import 'package:e_trun/features/training/presentation/providers/training_providers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime(2026, 1, 1);
  final membership = Membership(
    planName: 'Premium',
    gymName: 'FitClub',
    startDate: start,
    endDate: start.add(const Duration(days: 90)),
    status: MembershipStatus.active,
  );

  test('daysLeft reste entre 0 et la durée totale', () {
    expect(membership.daysLeft(start.add(const Duration(days: 30))), 60);
    expect(membership.daysLeft(start.add(const Duration(days: 200))), 0);
    expect(membership.daysLeft(start.subtract(const Duration(days: 10))), 90);
  });

  test('statusAt : actif, bientôt expiré, expiré', () {
    expect(
      membership.statusAt(start.add(const Duration(days: 30))),
      MembershipStatus.active,
    );
    expect(
      membership.statusAt(start.add(const Duration(days: 85))),
      MembershipStatus.expiringSoon,
    );
    expect(
      membership.statusAt(start.add(const Duration(days: 90))),
      MembershipStatus.expired,
    );
  });

  test('une séance par jour choisi, avec le bon nombre d\'exercices', () {
    const profile = MemberProfile(
      sex: 1,
      birthYear: 1995,
      height: 170,
      weight: 70,
      targetWeight: 65,
      goal: 1,
      days: [3, 0, 5],
    );
    final plan = weekPlan(profile);
    expect(plan.map((s) => s.day), [0, 3, 5]);
    for (final s in plan) {
      expect(movesFor(profile.goal, s.workout).length, s.workout.exercises);
    }
  });
}
