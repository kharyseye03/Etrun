import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../gyms/presentation/providers/gyms_providers.dart';
import '../widgets/auth_scaffold.dart';

/// Inscription : le compte global. L'enseigne se choisit juste après, sur
/// Trouver ma salle.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  String _password = '';
  String _confirm = '';

  bool get _mismatch => _confirm.isNotEmpty && _confirm != _password;

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      showLogo: true,
      title: 'Créons votre',
      emphasis: 'compte.',
      subtitle: 'Un seul compte pour toutes tes salles.',
      fields: [
        const Row(
          children: [
            Expanded(
              child: EtTextField(label: 'Prénom', hint: 'Awa'),
            ),
            SizedBox(width: AppDimens.md),
            Expanded(
              child: EtTextField(label: 'Nom', hint: 'Diop'),
            ),
          ],
        ),
        const EtTextField(
          label: 'E-mail',
          hint: 'awa.diop@mail.com',
          keyboardType: TextInputType.emailAddress,
        ),
        const EtTextField(
          label: 'Téléphone',
          hint: '77 123 45 67',
          keyboardType: TextInputType.phone,
          prefixText: '+221',
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EtTextField(
              label: 'Mot de passe',
              hint: '8 caractères minimum',
              obscure: true,
              // prefixIcon: Icons.lock_outline_rounded,
              // iconTint: AppColors.accentTint,
              onChanged: (v) => setState(() => _password = v),
            ),
            if (_password.isNotEmpty) ...[
              const SizedBox(height: AppDimens.sm),
              _PasswordStrength(password: _password),
            ],
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EtTextField(
              label: 'Confirmer le mot de passe',
              hint: 'Le même, une seconde fois',
              obscure: true,
              // prefixIcon: Icons.lock_outline_rounded,
              // iconTint: AppColors.accentTint,
              onChanged: (v) => setState(() => _confirm = v),
            ),
            if (_mismatch) ...[
              const SizedBox(height: AppDimens.sm),
              Text(
                'Les deux mots de passe ne correspondent pas.',
                style: AppTextStyles.caption.copyWith(
                  fontSize: 12,
                  color: AppColors.error,
                ),
              ),
            ],
          ],
        ),
      ],
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          EtButton(
            label: 'Créer mon compte',
            trailingArrow: true,
            onPressed: () {
              ref.read(myGymsProvider.notifier).reset();
              context.go(RoutePaths.onboardingGym);
            },
          ),
          const SizedBox(height: AppDimens.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Déjà membre ? ',
                style: AppTextStyles.caption.copyWith(fontSize: 14),
              ),
              Pressable(
                onTap: () => context.pushReplacement(RoutePaths.login),
                child: Text(
                  'Se connecter',
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.accent,
                    decorationThickness: 3,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Jauge en 3 segments sous le mot de passe : longueur, chiffre, majuscule
/// ou symbole. Indicative : c'est le serveur qui valide.
class _PasswordStrength extends StatelessWidget {
  const _PasswordStrength({required this.password});

  final String password;

  static const _labels = ['Trop court', 'Faible', 'Bon', 'Fort'];

  int get _score => [
    password.length >= 8,
    password.contains(RegExp(r'\d')),
    password.contains(RegExp(r'[A-Z!@#$%^&*(),.?":{}|<>_\-]')),
  ].where((ok) => ok).length;

  @override
  Widget build(BuildContext context) {
    final score = password.length < 8 ? 0 : _score;
    return Row(
      children: [
        for (var i = 0; i < 3; i++) ...[
          if (i > 0) const SizedBox(width: AppDimens.xs + 2),
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              height: 6,
              decoration: BoxDecoration(
                color: i < score ? AppColors.navy : AppColors.border,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ],
        const SizedBox(width: AppDimens.sm),
        Text(
          _labels[score],
          style: AppTextStyles.caption.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
