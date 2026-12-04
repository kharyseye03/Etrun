import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/constants/constants.dart';
import '../../../../shared/widgets/widgets.dart';

/// Gabarit commun aux écrans d'authentification.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.fields,
    required this.footer,
    this.emphasis,
    this.showLogo = false,
  });

  /// Logo provisoire à la place du bouton retour (inscription).
  final bool showLogo;

  final String title;
  final String subtitle;
  final List<Widget> fields;
  final Widget footer;

  /// Fin du titre, à la ligne et en gras : « Créons votre / compte. ».
  /// En navy et non en lime, illisible sur fond clair.
  final String? emphasis;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppDimens.xl),
                children:
                    [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: showLogo
                                ? const _Logo()
                                : const EtBackButton(filled: true),
                          ),
                          const SizedBox(height: AppDimens.xl),
                          emphasis == null
                              ? Text(title, style: AppTextStyles.headline)
                              : Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: '$title\n',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w300,
                                        ),
                                      ),
                                      TextSpan(text: emphasis),
                                    ],
                                  ),
                                  style: AppTextStyles.headline.copyWith(
                                    fontSize: 36,
                                  ),
                                ),
                          const SizedBox(height: AppDimens.sm),
                          Text(
                            subtitle,
                            style: AppTextStyles.caption.copyWith(fontSize: 15),
                          ),
                          const SizedBox(height: AppDimens.xxl),
                          for (final field in fields) ...[
                            field,
                            const SizedBox(height: AppDimens.lg),
                          ],
                        ]
                        .animate(interval: 60.ms)
                        .fadeIn(duration: 400.ms)
                        .slideY(begin: 0.15, curve: Curves.easeOutCubic),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.xl,
                AppDimens.sm,
                AppDimens.xl,
                AppDimens.xl,
              ),
              child: footer,
            ),
          ],
        ),
      ),
    );
  }
}

/// shortcut: logo provisoire (éclair + ETRUN), à remplacer par le vrai
/// logo dès qu'il existe.
class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.navy,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.bolt_rounded, color: AppColors.accent),
        ),
        const SizedBox(width: AppDimens.sm + 2),
        Text(
          'ETRUN',
          style: AppTextStyles.cardTitle.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }
}
