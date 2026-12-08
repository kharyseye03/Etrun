import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../gyms/presentation/providers/gyms_providers.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../providers/access_card_providers.dart';
import 'qr_validity_bar.dart';

/// Ouvre la carte d'accès en plein écran, par-dessus l'onglet courant.
/// On la ferme d'un glissement vers le bas ou avec la croix.
Future<void> showAccessCardSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    backgroundColor: AppColors.navy,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => const _AccessCard(),
  );
}

class _AccessCard extends ConsumerWidget {
  const _AccessCard();

  static final _muted = AppColors.cloud.withValues(alpha: 0.78);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pass = ref.watch(accessPassProvider);
    final hasGym = ref.watch(selectedGymProvider) != null;
    final membership = ref.watch(membershipProvider);
    final hasMembership = membership != null;

    final Widget body;
    if (!hasGym) {
      body = _Message(
        title: 'Pas encore de carte',
        text: 'Rejoins ta salle pour obtenir ta carte d\'accès.',
        actionLabel: 'Trouver ma salle',
        onAction: () {
          Navigator.pop(context);
          context.push(RoutePaths.findGym);
        },
      );
    } else if (!hasMembership) {
      body = _Message(
        title: 'Pas encore d\'abonnement',
        text: 'Ta carte apparaîtra ici dès que tu auras choisi une offre.',
        actionLabel: 'Choisir une offre',
        onAction: () {
          Navigator.pop(context);
          context.push(RoutePaths.plans);
        },
      );
    } else if (membership.expiredAt(DateTime.now())) {
      body = _Message(
        title: 'Abonnement expiré',
        text: "Renouvelle-le pour retrouver ta carte d'accès.",
        actionLabel: 'Renouveler',
        onAction: () {
          Navigator.pop(context);
          context.push(RoutePaths.plans);
        },
      );
    } else if (!pass.isValid) {
      body = _Message(title: 'Accès indisponible', text: pass.invalidReason!);
    } else {
      body = Column(
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: AppColors.accent.withValues(alpha: 0.18),
                  spreadRadius: 8,
                ),
              ],
            ),
            // Démo uniquement : en production on affiche le code du serveur.
            child: QrImageView(
              data: pass.qrData,
              size: 200,
              padding: EdgeInsets.zero,
              backgroundColor: AppColors.surface,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: AppColors.navy,
              ),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: AppColors.navy,
              ),
            ),
          ),
          const SizedBox(height: 28),
          Text(
            pass.memberName,
            style: AppTextStyles.cardTitle.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.cloud,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${pass.gymName} · ${pass.planName}',
            style: AppTextStyles.caption.copyWith(fontSize: 14, color: _muted),
          ),
          const SizedBox(height: AppDimens.lg),
          QrValidityBar(
            refreshAfter: pass.refreshAfter,
            lifetime: qrLifetime,
            onExpired: ref.read(accessPassProvider.notifier).refresh,
          ),
        ],
      );
    }

    // Presque tout l'écran : on devine l'onglet derrière, d'où le geste
    // pour fermer.
    return FractionallySizedBox(
      heightFactor: 0.94,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppDimens.xl,
          14,
          AppDimens.xl,
          AppDimens.xl,
        ),
        child: Column(
          children: [
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.cloud.withValues(alpha: 0.32),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(height: AppDimens.lg),
            Align(
              alignment: Alignment.centerRight,
              child: Pressable(
                onTap: () => Navigator.pop(context),
                child: Semantics(
                  button: true,
                  label: 'Fermer',
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.cloud.withValues(alpha: 0.10),
                      border: Border.all(
                        color: AppColors.cloud.withValues(alpha: 0.24),
                      ),
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: AppColors.cloud,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppDimens.lg),
            Text.rich(
              const TextSpan(
                children: [
                  TextSpan(
                    text: 'Ta carte ',
                    style: TextStyle(fontWeight: FontWeight.w300),
                  ),
                  TextSpan(
                    text: 'd\'accès.',
                    style: TextStyle(color: AppColors.accent),
                  ),
                ],
              ),
              style: AppTextStyles.headline.copyWith(
                fontSize: 32,
                color: AppColors.cloud,
              ),
            ),
            const SizedBox(height: AppDimens.sm),
            Text(
              'Présente-la au lecteur de l\'entrée.',
              style: AppTextStyles.caption.copyWith(
                fontSize: 15,
                color: _muted,
              ),
            ),
            const SizedBox(height: 36),
            body,
            const Spacer(),
            Text(
              'Glisse vers le bas pour fermer',
              style: AppTextStyles.caption.copyWith(
                fontSize: 13,
                color: AppColors.cloud.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.title,
    required this.text,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.cloud.withValues(alpha: 0.10),
          ),
          child: const Icon(
            Icons.qr_code_2_rounded,
            size: 40,
            color: AppColors.accent,
          ),
        ),
        const SizedBox(height: AppDimens.lg),
        Text(
          title,
          style: AppTextStyles.cardTitle.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.cloud,
          ),
        ),
        const SizedBox(height: AppDimens.xs),
        Text(
          text,
          textAlign: TextAlign.center,
          style: AppTextStyles.caption.copyWith(
            fontSize: 14,
            color: AppColors.cloud.withValues(alpha: 0.78),
          ),
        ),
        if (actionLabel != null) ...[
          const SizedBox(height: AppDimens.xl),
          EtButton.accent(label: actionLabel!, onPressed: onAction),
        ],
      ],
    );
  }
}
