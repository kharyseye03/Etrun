import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../gyms/presentation/providers/gyms_providers.dart';
import '../../../home/data/models/membership.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../../data/models/plan.dart';
import '../providers/plans_providers.dart';
import '../widgets/plan_tile.dart';

/// Récapitulatif : offre, salle principale si besoin, dates, prix final
/// et moyen de paiement, puis « Payer ».
class PlanRecapScreen extends ConsumerStatefulWidget {
  const PlanRecapScreen({super.key, required this.plan});

  final Plan plan;

  @override
  ConsumerState<PlanRecapScreen> createState() => _PlanRecapScreenState();
}

class _PlanRecapScreenState extends ConsumerState<PlanRecapScreen> {
  static final _date = DateFormat('d MMMM y', 'fr_FR');

  String? _club;
  PaymentMethod _method = PaymentMethod.wave;
  bool _paying = false;

  Future<void> _pay({
    required String gymId,
    required String gymName,
    required DateTime start,
    required DateTime end,
  }) async {
    HapticFeedback.mediumImpact();
    setState(() => _paying = true);
    // shortcut: paiement simulé, l'API d'achat n'existe pas encore
    // (etrun.md) ; brancher Wave, Orange Money et la carte ici.
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    ref
        .read(purchasedMembershipsProvider.notifier)
        .update(
          (all) => {
            ...all,
            gymId: Membership(
              planName: widget.plan.name,
              gymName: _club ?? gymName,
              startDate: start,
              endDate: end,
              status: MembershipStatus.active,
            ),
          },
        );
    ref
        .read(purchasesProvider.notifier)
        .update(
          (all) => [
            (
              plan: widget.plan.name,
              gym: _club ?? gymName,
              amount: widget.plan.price,
              method: _method,
              date: DateTime.now(),
            ),
            ...all,
          ],
        );
    ref.read(myGymsProvider.notifier).subscribe(gymId);
    context.go(RoutePaths.planConfirmed, extra: widget.plan);
  }

  @override
  Widget build(BuildContext context) {
    final plan = widget.plan;
    final gym = ref.watch(selectedGymProvider);
    final clubs = ref.watch(clubsProvider);
    final today = DateUtils.dateOnly(DateTime.now());
    final current = ref.watch(membershipProvider);
    // Renouvellement avant la fin : la nouvelle formule prend le relais.
    final start = current == null || current.expiredAt(today)
        ? today
        : DateUtils.dateOnly(current.endDate).add(const Duration(days: 1));
    final end = plan.endFrom(start);
    // Une formule limitée à une salle demande laquelle, sauf si
    // l'enseigne n'en a qu'une.
    final needsClub = !plan.allClubs && clubs.length > 1;
    final club = needsClub ? _club : (clubs.length == 1 ? clubs.first : null);
    final ready = gym != null && (!needsClub || _club != null) && !_paying;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppDimens.screenPadding,
                  AppDimens.md,
                  AppDimens.screenPadding,
                  AppDimens.xl,
                ),
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: EtBackButton(),
                  ),
                  const SizedBox(height: AppDimens.xl),
                  Text(
                    'Récapitulatif.',
                    style: AppTextStyles.headline.copyWith(fontSize: 30),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Vérifie ton offre avant de payer.',
                    style: AppTextStyles.caption.copyWith(fontSize: 14),
                  ),
                  const SizedBox(height: AppDimens.xl),
                  _Box(
                    children: [
                      _Line('Offre', '${plan.name} · ${plan.durationLabel}'),
                      if (plan.allClubs && gym != null)
                        _Line('Salles', 'Toutes les salles ${gym.name}')
                      else if (club != null && !needsClub)
                        _Line('Salle', club),
                      _Line('Début', _date.format(start)),
                      _Line(
                        plan.months == 0 ? 'Valable' : 'Fin',
                        plan.months == 0
                            ? 'aujourd\'hui seulement'
                            : _date.format(end),
                      ),
                    ],
                  ),
                  if (needsClub) ...[
                    const SizedBox(height: AppDimens.xl),
                    const _Title('Ta salle principale'),
                    for (final c in clubs) ...[
                      _Choice(
                        label: c,
                        selected: _club == c,
                        onTap: () => setState(() => _club = c),
                      ),
                      const SizedBox(height: AppDimens.sm),
                    ],
                  ],
                  const SizedBox(height: AppDimens.xl),
                  const _Title('Moyen de paiement'),
                  for (final m in PaymentMethod.values) ...[
                    _Choice(
                      label: m.label,
                      hint: _method == m ? m.hint : null,
                      leading: _PayMark(method: m),
                      selected: _method == m,
                      onTap: () => setState(() => _method = m),
                    ),
                    const SizedBox(height: AppDimens.sm),
                  ],
                  const SizedBox(height: AppDimens.lg),
                  _Box(
                    children: [
                      _Line(plan.name, formatFcfa(plan.price)),
                      const _Line('Remise', '0 F'),
                      const Divider(height: AppDimens.lg),
                      _Line('Total', formatFcfa(plan.price), strong: true),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(AppDimens.md),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: EtButton(
                label: _paying
                    ? 'Paiement en cours…'
                    : needsClub && _club == null
                    ? 'Choisis ta salle principale'
                    : 'Payer ${formatFcfa(plan.price)}',
                trailingArrow: !_paying,
                onPressed: ready
                    ? () => _pay(
                        gymId: gym.id,
                        gymName: gym.name,
                        start: start,
                        end: end,
                      )
                    : null,
              ),
            ),
          ],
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
      padding: const EdgeInsets.only(bottom: AppDimens.md),
      child: Text(
        text,
        style: AppTextStyles.cardTitle.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      child: Column(children: children),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, {this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: strong
                ? AppTextStyles.cardTitle.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  )
                : AppTextStyles.caption.copyWith(fontSize: 14),
          ),
          const SizedBox(width: AppDimens.md),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppTextStyles.cardTitle.copyWith(
                fontSize: strong ? 20 : 14,
                fontWeight: strong ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ligne à choix unique : salle principale ou moyen de paiement.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
    this.hint,
    this.leading,
  });

  final String label;
  final String? hint;
  final Widget? leading;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Pressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.accent : AppColors.border,
              width: selected ? 2 : 1.5,
            ),
          ),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: AppDimens.md),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: AppTextStyles.cardTitle.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (hint != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        hint!,
                        style: AppTextStyles.caption.copyWith(fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppDimens.sm),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? AppColors.navy : Colors.transparent,
                  border: Border.all(
                    color: selected ? AppColors.accent : AppColors.borderRaised,
                    width: 2,
                  ),
                ),
                child: selected
                    ? const Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: AppColors.cloud,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pastille d'un moyen de paiement. shortcut: initiales sur la couleur
/// de chaque service, en attendant leurs logos officiels.
class _PayMark extends StatelessWidget {
  const _PayMark({required this.method});

  final PaymentMethod method;

  @override
  Widget build(BuildContext context) {
    final (bg, child) = switch (method) {
      PaymentMethod.wave => (
        const Color(0xFF1DC8F2),
        const Text('W', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      PaymentMethod.orangeMoney => (
        const Color(0xFFFF7900),
        const Text('OM', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      PaymentMethod.card => (
        AppColors.navyTint,
        const Icon(
          Icons.credit_card_rounded,
          size: 20,
          color: AppColors.textPrimary,
        ),
      ),
    };

    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: DefaultTextStyle(
        style: AppTextStyles.caption.copyWith(
          fontSize: 14,
          color: method == PaymentMethod.card ? AppColors.navy : Colors.white,
        ),
        child: child,
      ),
    );
  }
}
