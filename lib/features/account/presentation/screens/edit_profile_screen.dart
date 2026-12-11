import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/constants.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../auth/presentation/widgets/auth_scaffold.dart';
import '../../../home/presentation/providers/home_providers.dart';

/// Prénom, nom et e-mail. La photo viendra avec le choix d'image.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late final _first = TextEditingController(
    text: ref.read(memberFirstNameProvider),
  );
  late final _last = TextEditingController(
    text: ref.read(memberLastNameProvider),
  );
  late final _email = TextEditingController(
    text: ref.read(memberEmailProvider),
  );
  String? _error;

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _email.dispose();
    super.dispose();
  }

  void _save() {
    final first = _first.text.trim();
    final last = _last.text.trim();
    final email = _email.text.trim();
    if (first.isEmpty || last.isEmpty) {
      setState(() => _error = 'Indique ton prénom et ton nom.');
      return;
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      setState(() => _error = 'Cet e-mail ne semble pas valide.');
      return;
    }
    HapticFeedback.mediumImpact();
    // shortcut: enregistré en mémoire, à envoyer à l'API (PATCH du membre).
    ref.read(memberFirstNameProvider.notifier).state = first;
    ref.read(memberLastNameProvider.notifier).state = last;
    ref.read(memberEmailProvider.notifier).state = email;
    context.pop();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Profil mis à jour')));
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Mon profil',
      subtitle: 'Ces informations apparaissent sur ta carte d\'accès.',
      fields: [
        EtTextField(
          label: 'Prénom',
          controller: _first,
          prefixIcon: Icons.person_outline_rounded,
          textInputAction: TextInputAction.next,
        ),
        EtTextField(
          label: 'Nom',
          controller: _last,
          prefixIcon: Icons.badge_outlined,
          textInputAction: TextInputAction.next,
        ),
        EtTextField(
          label: 'E-mail',
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          prefixIcon: Icons.alternate_email_rounded,
          textInputAction: TextInputAction.done,
        ),
        if (_error != null)
          Text(
            _error!,
            style: AppTextStyles.caption.copyWith(color: AppColors.error),
          ),
      ],
      footer: EtButton(label: 'Enregistrer', onPressed: _save),
    );
  }
}
