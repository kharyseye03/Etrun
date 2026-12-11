import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../gyms/presentation/providers/gyms_providers.dart';
import '../widgets/auth_scaffold.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  /// Où aller après connexion, selon les enseignes du membre (§2) :
  /// aucune → Accueil « sans salle », une seule → Accueil, plusieurs → choix.
  void _routeAfterLogin(BuildContext context, WidgetRef ref) {
    final joined = ref.read(myGymsProvider).joinedIds;
    switch (joined.length) {
      case 0:
        context.go(RoutePaths.home);
      case 1:
        ref.read(myGymsProvider.notifier).select(joined.single);
        context.go(RoutePaths.home);
      default:
        context.go(RoutePaths.myGyms);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AuthScaffold(
      dark: true,
      title: 'Bon retour',
      subtitle: 'Connecte-toi pour retrouver ta salle.',
      fields: [
        const EtTextField(
          label: 'E-mail',
          hint: 'awa.diop@mail.com',
          keyboardType: TextInputType.emailAddress,
          prefixIcon: Icons.alternate_email_rounded,
          textInputAction: TextInputAction.next,
        ),
        const EtTextField(
          label: 'Mot de passe',
          hint: '••••••••',
          obscure: true,
          prefixIcon: Icons.lock_outline_rounded,
        ),
        Align(
          alignment: Alignment.centerRight,
          child: Pressable(
            onTap: () => context.push(RoutePaths.forgotPassword),
            child: Text(
              'Mot de passe oublié ?',
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.lime,
              ),
            ),
          ),
        ),
      ],
      footer: EtButton(
        label: 'Se connecter',
        onPressed: () => _routeAfterLogin(context, ref),
      ),
    );
  }
}
