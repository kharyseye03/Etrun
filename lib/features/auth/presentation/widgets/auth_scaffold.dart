import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    this.dark = false,
  });

  /// Fond Encre (palette C, à l'essai sur l'inscription).
  final bool dark;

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
    final scaffold = Scaffold(
      backgroundColor: dark ? AppColors.ink : null,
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
                                ? _Logo(dark: dark)
                                : const EtBackButton(filled: true),
                          ),
                          const SizedBox(height: AppDimens.xl),
                          emphasis == null
                              ? Text(
                                  title,
                                  style: AppTextStyles.headline.copyWith(
                                    color: dark ? AppColors.inkText : null,
                                  ),
                                )
                              : Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: '$title\n',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w300,
                                        ),
                                      ),
                                      TextSpan(
                                        text: emphasis,
                                        style: TextStyle(
                                          color: dark ? AppColors.lime : null,
                                        ),
                                      ),
                                    ],
                                  ),
                                  style: AppTextStyles.headline.copyWith(
                                    fontSize: 36,
                                    color: dark ? AppColors.inkText : null,
                                  ),
                                ),
                          const SizedBox(height: AppDimens.sm),
                          Text(
                            subtitle,
                            style: AppTextStyles.caption.copyWith(
                              fontSize: 15,
                              color: dark ? AppColors.inkMuted : null,
                            ),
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
    return dark ? EncreTheme(child: scaffold) : scaffold;
  }
}

/// Passe un écran en fond Encre : barre d'état claire, et thème sombre que
/// les champs et boutons lisent pour s'adapter.
class EncreTheme extends StatelessWidget {
  const EncreTheme({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Theme(
        data: Theme.of(context).copyWith(brightness: Brightness.dark),
        child: child,
      ),
    );
  }
}

/// shortcut: logo provisoire (symbole + ETRUN), à remplacer par le vrai
/// logo dès qu'il existe.
class _Logo extends StatelessWidget {
  const _Logo({required this.dark});

  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: dark ? AppColors.inkCard : AppColors.navy,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: EtrunMark(
            height: 15,
            color: dark ? AppColors.inkText : AppColors.cloud,
            accentColor: dark ? AppColors.lime : AppColors.accent,
          ),
        ),
        const SizedBox(width: AppDimens.sm + 2),
        Text(
          'ETRUN',
          style: AppTextStyles.cardTitle.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
            color: dark ? AppColors.inkText : null,
          ),
        ),
      ],
    );
  }
}
