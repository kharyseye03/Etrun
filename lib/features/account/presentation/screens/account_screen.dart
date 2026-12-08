import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../gyms/data/models/gym.dart';
import '../../../gyms/presentation/providers/gyms_providers.dart';
import '../../../home/data/models/membership.dart';
import '../../../home/presentation/providers/home_providers.dart';

/// Mon compte : profil, abonnement, enseignes, réglages, déconnexion.
class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  static final _date = DateFormat('d MMMM y', 'fr_FR');

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String action,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(action),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final first = ref.watch(memberFirstNameProvider);
    final last = ref.watch(memberLastNameProvider);
    final email = ref.watch(memberEmailProvider);
    final gym = ref.watch(selectedGymProvider);
    final gyms = ref.watch(joinedGymsProvider);
    final membership = ref.watch(membershipProvider);
    final initials =
        '${first.isEmpty ? '' : first[0]}${last.isEmpty ? '' : last[0]}'
            .toUpperCase();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          // Marge basse : la barre du bas passe par-dessus.
          padding: const EdgeInsets.fromLTRB(
            AppDimens.screenPadding,
            AppDimens.lg,
            AppDimens.screenPadding,
            130,
          ),
          children: [
            Text(
              'Mon compte',
              style: AppTextStyles.headline.copyWith(fontSize: 28),
            ),
            const SizedBox(height: AppDimens.lg),

            // ── Profil ──
            Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.navy,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    initials,
                    style: AppTextStyles.cardTitle.copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.cloud,
                    ),
                  ),
                ),
                const SizedBox(width: AppDimens.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$first $last',
                        style: AppTextStyles.cardTitle.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimens.md),
            _Group(
              children: [
                _Row(
                  icon: Icons.edit_outlined,
                  label: 'Modifier mon profil',
                  onTap: () => context.push(RoutePaths.editProfile),
                ),
                _Row(
                  icon: Icons.lock_outline_rounded,
                  label: 'Changer mon mot de passe',
                  onTap: () => context.push(RoutePaths.changePassword),
                ),
              ],
            ),

            // ── Abonnement ──
            const _Title('Mon abonnement'),
            if (gym == null)
              _Group(
                children: [
                  _Row(
                    icon: Icons.place_outlined,
                    label: 'Trouver ma salle',
                    onTap: () => context.push(RoutePaths.findGym),
                  ),
                ],
              )
            else if (membership == null)
              _Group(
                children: [
                  _Row(
                    icon: Icons.card_membership_outlined,
                    label: 'Pas d\'abonnement chez ${gym.name}',
                    value: 'Choisir une offre',
                    onTap: () => context.push(RoutePaths.plans),
                  ),
                ],
              )
            else
              _Group(
                children: [
                  _Row(
                    icon: Icons.card_membership_outlined,
                    label: membership.planName,
                    sub:
                        '${gym.name} · jusqu\'au ${_date.format(membership.endDate)}',
                    trailing: switch (membership.statusAt(DateTime.now())) {
                      MembershipStatus.active => const _Pill(
                        'Actif',
                        accent: true,
                      ),
                      MembershipStatus.expiringSoon => const _Pill(
                        'Bientôt expiré',
                      ),
                      MembershipStatus.expired => const _Pill('Expiré'),
                      MembershipStatus.suspended => const _Pill('Suspendu'),
                    },
                  ),
                  if (membership.statusAt(DateTime.now()) !=
                      MembershipStatus.active)
                    _Row(
                      icon: Icons.autorenew_rounded,
                      label: 'Renouveler mon abonnement',
                      onTap: () => context.push(RoutePaths.plans),
                    ),
                  _Row(
                    icon: Icons.receipt_long_outlined,
                    label: 'Historique d\'achats',
                    onTap: () => context.push(RoutePaths.purchases),
                  ),
                ],
              ),

            // ── Enseignes ──
            const _Title('Mes enseignes'),
            _Group(
              children: [
                for (final g in gyms)
                  _Row(
                    leading: _GymMark(gym: g),
                    label: g.name,
                    sub: g.clubsLabel,
                    trailing: g.id == gym?.id
                        ? const _Pill('Ouverte')
                        : const Icon(
                            Icons.more_horiz_rounded,
                            color: AppColors.textSecondary,
                          ),
                    onTap: () => _gymActions(context, ref, g, g.id == gym?.id),
                  ),
                _Row(
                  icon: Icons.add_rounded,
                  label: 'Rejoindre une autre enseigne',
                  onTap: () => context.push(RoutePaths.findGym),
                ),
              ],
            ),

            // ── Réglages ──
            const _Title('Réglages'),
            const _Group(
              children: [
                // À coder plus tard : thème sombre navy (voir app_colors.dart).
                _Row(
                  icon: Icons.dark_mode_outlined,
                  label: 'Mode sombre',
                  soon: true,
                ),
                _Row(
                  icon: Icons.notifications_none_rounded,
                  label: 'Notifications',
                  soon: true,
                ),
                _Row(
                  icon: Icons.language_rounded,
                  label: 'Langue',
                  value: 'Français',
                ),
              ],
            ),
            const SizedBox(height: AppDimens.lg),
            _Group(
              children: [
                _Row(
                  icon: Icons.logout_rounded,
                  label: 'Se déconnecter',
                  danger: true,
                  onTap: () async {
                    final ok = await _confirm(
                      context,
                      title: 'Se déconnecter ?',
                      message: 'Tu pourras te reconnecter à tout moment.',
                      action: 'Se déconnecter',
                    );
                    if (ok && context.mounted) context.go(RoutePaths.welcome);
                  },
                ),
              ],
            ),
            const SizedBox(height: AppDimens.lg),
            Center(
              child: Text(
                'Etrun · version 1.0.0',
                style: AppTextStyles.caption.copyWith(
                  fontSize: 12,
                  color: AppColors.textHint,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _gymActions(BuildContext context, WidgetRef ref, Gym gym, bool open) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimens.screenPadding,
            0,
            AppDimens.screenPadding,
            AppDimens.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                gym.name,
                style: AppTextStyles.cardTitle.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppDimens.md),
              if (!open)
                _Row(
                  icon: Icons.storefront_outlined,
                  label: 'Ouvrir cette enseigne',
                  onTap: () {
                    Navigator.pop(sheet);
                    ref.read(myGymsProvider.notifier).select(gym.id);
                    context.go(RoutePaths.home);
                  },
                ),
              _Row(
                icon: Icons.exit_to_app_rounded,
                label: 'Quitter cette enseigne',
                danger: true,
                onTap: () async {
                  Navigator.pop(sheet);
                  final ok = await _confirm(
                    context,
                    title: 'Quitter ${gym.name} ?',
                    message:
                        'Tu ne verras plus ses cours ni ta carte d\'accès. '
                        'Tu pourras la rejoindre à nouveau plus tard.',
                    action: 'Quitter',
                  );
                  if (ok) ref.read(myGymsProvider.notifier).leave(gym.id);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: AppDimens.xl,
        bottom: AppDimens.sm + 2,
      ),
      child: Text(
        text,
        style: AppTextStyles.cardTitle.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Bloc de lignes séparées par un trait fin.
class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, c) in children.indexed) ...[
            if (i > 0)
              const Divider(height: 1, indent: 56, color: AppColors.border),
            c,
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    this.icon,
    this.leading,
    this.sub,
    this.value,
    this.trailing,
    this.onTap,
    this.soon = false,
    this.danger = false,
  });

  final String label;
  final IconData? icon;
  final Widget? leading;
  final String? sub;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Pas encore disponible : grisé, pastille « Bientôt ».
  final bool soon;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.error : AppColors.textPrimary;

    return Semantics(
      button: onTap != null,
      label: soon ? '$label, bientôt disponible' : label,
      child: InkWell(
        onTap: soon ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              SizedBox(
                width: 30,
                child:
                    leading ??
                    Icon(
                      icon,
                      size: 22,
                      color: soon ? AppColors.textHint : color,
                    ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: AppTextStyles.cardTitle.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: soon ? AppColors.textHint : color,
                      ),
                    ),
                    if (sub != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        sub!,
                        style: AppTextStyles.caption.copyWith(fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
              if (soon)
                const _Pill('Bientôt')
              else if (trailing != null)
                trailing!
              else if (value != null) ...[
                Text(
                  value!,
                  style: AppTextStyles.caption.copyWith(fontSize: 13),
                ),
                if (onTap != null)
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textHint,
                  ),
              ] else if (onTap != null && !danger)
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textHint,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.text, {this.accent = false});

  final String text;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: accent ? AppColors.accent : AppColors.surfaceSunken,
        borderRadius: BorderRadius.circular(AppDimens.radiusPill),
      ),
      child: Text(
        text,
        style: AppTextStyles.caption.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: accent ? AppColors.navy : AppColors.textSecondary,
        ),
      ),
    );
  }
}

/// Monogramme de l'enseigne en attendant les logos.
class _GymMark extends StatelessWidget {
  const _GymMark({required this.gym});

  final Gym gym;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: gym.brandColor,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        gym.initials,
        style: AppTextStyles.caption.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}
