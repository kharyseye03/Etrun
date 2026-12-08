import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/constants.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../auth/presentation/widgets/auth_scaffold.dart';

/// Mot de passe actuel, nouveau, confirmation.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _save() {
    final error = switch (true) {
      _ when _current.text.isEmpty => 'Indique ton mot de passe actuel.',
      _ when _next.text.length < 8 =>
        'Le nouveau mot de passe doit faire au moins 8 caractères.',
      _ when _next.text == _current.text =>
        'Choisis un mot de passe différent de l\'actuel.',
      _ when _next.text != _confirm.text =>
        'Les deux mots de passe ne correspondent pas.',
      _ => null,
    };
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    HapticFeedback.mediumImpact();
    // shortcut: pas encore d'API ; le mot de passe actuel sera vérifié
    // côté serveur au branchement.
    context.pop();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Mot de passe modifié')));
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Mot de passe',
      subtitle: 'Au moins 8 caractères. Évite celui d\'un autre compte.',
      fields: [
        EtTextField(
          label: 'Mot de passe actuel',
          controller: _current,
          obscure: true,
          prefixIcon: Icons.lock_outline_rounded,
          textInputAction: TextInputAction.next,
        ),
        EtTextField(
          label: 'Nouveau mot de passe',
          controller: _next,
          obscure: true,
          prefixIcon: Icons.key_rounded,
          textInputAction: TextInputAction.next,
        ),
        EtTextField(
          label: 'Confirme le nouveau',
          controller: _confirm,
          obscure: true,
          prefixIcon: Icons.key_rounded,
          textInputAction: TextInputAction.done,
        ),
        if (_error != null)
          Text(
            _error!,
            style: AppTextStyles.caption.copyWith(color: AppColors.error),
          ),
      ],
      footer: EtButton(label: 'Changer le mot de passe', onPressed: _save),
    );
  }
}
