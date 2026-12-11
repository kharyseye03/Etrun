import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/constants.dart';
import '../../../../shared/widgets/widgets.dart';
import '../widgets/auth_scaffold.dart';

/// Demande du lien de réinitialisation, puis confirmation d'envoi.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _send() {
    HapticFeedback.mediumImpact();
    setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: _sent
          ? _SentView(
              key: const ValueKey('sent'),
              email: _email.text.trim(),
              onResend: () => setState(() => _sent = false),
            )
          : AuthScaffold(
              key: const ValueKey('form'),
              dark: true,
              title: 'Mot de passe oublié',
              subtitle:
                  'Indique l\'e-mail de ton compte, on t\'envoie un lien '
                  'pour en choisir un nouveau.',
              fields: [
                EtTextField(
                  label: 'E-mail',
                  hint: 'awa.diop@mail.com',
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.alternate_email_rounded,
                  textInputAction: TextInputAction.send,
                ),
              ],
              footer: EtButton(label: 'Envoyer le lien', onPressed: _send),
            ),
    );
  }
}

class _SentView extends StatelessWidget {
  const _SentView({super.key, required this.email, required this.onResend});

  final String email;
  final VoidCallback onResend;

  @override
  Widget build(BuildContext context) {
    // Message volontairement neutre : on ne révèle pas si un compte
    // existe pour cette adresse.
    final target = email.isEmpty ? 'cette adresse' : email;

    return EncreTheme(
      child: Scaffold(
        backgroundColor: AppColors.ink,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppDimens.xl),
            child: Column(
              children: [
                const Spacer(),
                Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: AppColors.lime.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.lime.withValues(alpha: 0.35),
                        ),
                      ),
                      child: const Icon(
                        Icons.mark_email_read_outlined,
                        size: 42,
                        color: AppColors.lime,
                      ),
                    )
                    .animate()
                    .scaleXY(
                      begin: 0.5,
                      duration: 600.ms,
                      curve: Curves.easeOutBack,
                    )
                    .fadeIn(),
                const SizedBox(height: AppDimens.xl),
                Text(
                  'Vérifie ta boîte mail',
                  style: AppTextStyles.headline.copyWith(
                    color: AppColors.inkText,
                  ),
                  textAlign: TextAlign.center,
                ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2),
                const SizedBox(height: AppDimens.md),
                Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(text: 'Si un compte existe pour '),
                      TextSpan(
                        text: target,
                        style: const TextStyle(color: AppColors.inkText),
                      ),
                      const TextSpan(
                        text:
                            ', tu vas recevoir un lien pour choisir un '
                            'nouveau mot de passe.',
                      ),
                    ],
                  ),
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 15,
                    color: AppColors.inkMuted,
                  ),
                  textAlign: TextAlign.center,
                ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2),
                const Spacer(),
                EtButton(
                  label: 'Retour à la connexion',
                  onPressed: () => context.pop(),
                ).animate().fadeIn(delay: 450.ms).slideY(begin: 0.4),
                const SizedBox(height: AppDimens.xs),
                EtButton.ghost(
                  label: 'Je n\'ai rien reçu',
                  onPressed: onResend,
                ).animate().fadeIn(delay: 550.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
