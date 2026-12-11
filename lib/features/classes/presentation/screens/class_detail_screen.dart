import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../../data/models/gym_class.dart';
import '../providers/classes_providers.dart';

/// Fiche d'un cours : horaire, coach, niveau, places et bouton Réserver
/// (ou Liste d'attente quand il est complet).
class ClassDetailScreen extends ConsumerWidget {
  const ClassDetailScreen({super.key, required this.course});

  final GymClass course;

  static final _day = DateFormat('EEEE d MMMM', 'fr_FR');
  static final _hour = DateFormat('HH:mm', 'fr_FR');

  void _toast(BuildContext context, String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.navy,
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = course;
    final bookings = ref.watch(bookingsProvider);
    final notifier = ref.read(bookingsProvider.notifier);
    final hasMembership = ref.watch(membershipProvider) != null;
    final booked = bookings.booked.contains(c.id);
    final waitlisted = bookings.waitlisted.contains(c.id);
    final started = c.startsAt.isBefore(DateTime.now());
    // Le membre qui réserve prend une place.
    final spots = c.spotsLeft - (booked ? 1 : 0);
    final taken = c.capacity - spots;

    final Widget action;
    if (started) {
      action = const EtButton(label: 'Ce cours a déjà commencé');
    } else if (!hasMembership) {
      action = EtButton(
        label: 'Choisir une offre pour réserver',
        trailingArrow: true,
        onPressed: () => context.push(RoutePaths.plans),
      );
    } else if (booked) {
      action = EtButton.secondary(
        label: 'Annuler ma réservation',
        onPressed: () {
          notifier.cancel(c.id);
          _toast(context, 'Réservation annulée.');
        },
      );
    } else if (c.isFull && waitlisted) {
      action = EtButton.secondary(
        label: 'Quitter la liste d\'attente',
        onPressed: () {
          notifier.leaveWaitlist(c.id);
          _toast(context, 'Tu as quitté la liste d\'attente.');
        },
      );
    } else if (c.isFull) {
      action = EtButton(
        label: 'Rejoindre la liste d\'attente',
        trailingArrow: true,
        onPressed: () {
          HapticFeedback.mediumImpact();
          notifier.joinWaitlist(c.id);
          _toast(context, 'On te prévient si une place se libère.');
        },
      );
    } else {
      action = EtButton(
        label: 'Réserver ma place',
        trailingArrow: true,
        onPressed: () {
          HapticFeedback.mediumImpact();
          // shortcut: réservation locale, à remplacer par POST
          // /classes/bookings et le message renvoyé par le serveur.
          notifier.book(c.id);
          _toast(context, 'C\'est réservé ! À ${_hour.format(c.startsAt)}.');
        },
      );
    }

    return Scaffold(
      body: Column(
        children: [
          // En-tête navy : l'essentiel en grand.
          Container(
            width: double.infinity,
            color: AppColors.navy,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimens.screenPadding,
                  AppDimens.md,
                  AppDimens.screenPadding,
                  AppDimens.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const EtBackButton(),
                    const SizedBox(height: AppDimens.xl),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.cloud.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(
                          AppDimens.radiusPill,
                        ),
                      ),
                      child: Text(
                        c.category,
                        style: AppTextStyles.caption.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.cloud,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppDimens.md),
                    Text(
                      c.name,
                      style: AppTextStyles.headline.copyWith(
                        fontSize: 32,
                        color: AppColors.cloud,
                      ),
                    ),
                    const SizedBox(height: AppDimens.sm),
                    Text(
                      '${_capitalize(_day.format(c.startsAt))} · '
                      '${_hour.format(c.startsAt)} – ${_hour.format(c.endsAt)}',
                      style: AppTextStyles.caption.copyWith(
                        fontSize: 15,
                        color: AppColors.cloud.withValues(alpha: 0.8),
                      ),
                    ),
                    if (booked || waitlisted) ...[
                      const SizedBox(height: AppDimens.md),
                      Row(
                        children: [
                          Icon(
                            booked
                                ? Icons.check_circle_rounded
                                : Icons.hourglass_top_rounded,
                            size: 18,
                            color: AppColors.accent,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            booked
                                ? 'Ta place est réservée'
                                : 'Tu es sur la liste d\'attente',
                            style: AppTextStyles.caption.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.accent,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppDimens.screenPadding),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _Fact(
                        icon: Icons.person_outline_rounded,
                        label: 'Coach',
                        value: c.coach.replaceFirst('Coach ', ''),
                      ),
                    ),
                    const SizedBox(width: AppDimens.sm),
                    Expanded(
                      child: _Fact(
                        icon: Icons.place_outlined,
                        label: 'Lieu',
                        value: c.studio,
                      ),
                    ),
                    const SizedBox(width: AppDimens.sm),
                    Expanded(
                      child: _Fact(
                        icon: Icons.bolt_rounded,
                        label: 'Niveau',
                        value: c.level,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimens.xl),
                Row(
                  children: [
                    Text(
                      'Places',
                      style: AppTextStyles.cardTitle.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      spots <= 0 ? 'Complet' : '$spots sur ${c.capacity}',
                      style: AppTextStyles.caption.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: spots <= 0
                            ? AppColors.error
                            : AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimens.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                  child: LinearProgressIndicator(
                    value: taken / c.capacity,
                    minHeight: 8,
                    backgroundColor: AppColors.navyTint,
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(height: AppDimens.xl),
                Text(
                  'Le cours',
                  style: AppTextStyles.cardTitle.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppDimens.sm),
                Text(
                  c.description,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(
              AppDimens.md,
              AppDimens.md,
              AppDimens.md,
              AppDimens.md + MediaQuery.paddingOf(context).bottom,
            ),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: action,
          ),
        ],
      ),
    );
  }

  static String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceSunken,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(height: AppDimens.sm),
          Text(label, style: AppTextStyles.caption.copyWith(fontSize: 12)),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 2,
            style: AppTextStyles.cardTitle.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
